import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/assessment_repository.dart';
import '../../../core/providers/app_providers.dart';
import '../attention/attention_trial_generator.dart';
import '../executive/executive_trial_generator.dart';
import '../memory/memory_trial_generator.dart';
import '../visuospatial/visuospatial_trial_generator.dart';
import 'assessment_models.dart';

/// Immutable UI snapshot for an active or recovering assessment session.
class AssessmentSessionState {
  const AssessmentSessionState({
    required this.phase,
    this.sessionId,
    this.plan,
    this.remainingTrials = const [],
    this.persistedActiveElapsedMs = 0,
    this.trialSubmittedLocked = false,
    this.trialResetCounter = 0,
    this.completionBundle,
    this.errorMessage,
  });

  final SessionPhase phase;
  final String? sessionId;
  final SessionPlan? plan;
  final List<PlannedTrial> remainingTrials;
  final int persistedActiveElapsedMs;
  final bool trialSubmittedLocked;
  final int trialResetCounter;
  final SessionCompletionBundle? completionBundle;
  final String? errorMessage;

  PlannedTrial? get currentTrial =>
      remainingTrials.isNotEmpty ? remainingTrials.first : null;

  int get totalTrials => plan?.trials.length ?? 0;

  int get currentStepNumber {
    if (plan == null || remainingTrials.isEmpty) return totalTrials;
    return currentTrial!.sequenceOrder + 1;
  }

  AssessmentSessionState copyWith({
    SessionPhase? phase,
    String? sessionId,
    SessionPlan? plan,
    List<PlannedTrial>? remainingTrials,
    int? persistedActiveElapsedMs,
    bool? trialSubmittedLocked,
    int? trialResetCounter,
    SessionCompletionBundle? completionBundle,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AssessmentSessionState(
      phase: phase ?? this.phase,
      sessionId: sessionId ?? this.sessionId,
      plan: plan ?? this.plan,
      remainingTrials: remainingTrials ?? this.remainingTrials,
      persistedActiveElapsedMs:
          persistedActiveElapsedMs ?? this.persistedActiveElapsedMs,
      trialSubmittedLocked: trialSubmittedLocked ?? this.trialSubmittedLocked,
      trialResetCounter: trialResetCounter ?? this.trialResetCounter,
      completionBundle: completionBundle ?? this.completionBundle,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Manages session creation, trial sequencing, monotonic RT timing, pause/resume, and recovery.
class AssessmentSessionController extends StateNotifier<AssessmentSessionState> {
  AssessmentSessionController(this._repo, this._ref)
    : super(const AssessmentSessionState(phase: SessionPhase.idle));

  final AssessmentRepository _repo;
  final Ref _ref;

  final Stopwatch _sessionStopwatch = Stopwatch();
  final Stopwatch _trialStopwatch = Stopwatch();
  bool _busy = false;

  static SessionPlan buildPlan(String activityCode, int seed) {
    return switch (activityCode) {
      ActivityCodes.memoryObjectRecall =>
        MemoryTrialGenerator.generateObjectRecallPlan(seed),
      ActivityCodes.memoryPairMatch =>
        MemoryTrialGenerator.generatePairMatchPlan(seed),
      ActivityCodes.attentionTargetScan =>
        AttentionTrialGenerator.generateTargetScanPlan(seed),
      ActivityCodes.attentionRuleDiscrimination =>
        AttentionTrialGenerator.generateRuleDiscriminationPlan(seed),
      ActivityCodes.executiveCueSwitch =>
        ExecutiveTrialGenerator.generateCueSwitchPlan(seed),
      ActivityCodes.executiveStepSequencing =>
        ExecutiveTrialGenerator.generateStepSequencingPlan(seed),
      ActivityCodes.visuospatialPatternMatrix =>
        VisuospatialTrialGenerator.generatePatternMatrixPlan(seed),
      ActivityCodes.visuospatialMentalRotation =>
        VisuospatialTrialGenerator.generateMentalRotationPlan(seed),
      _ => throw ArgumentError('Unsupported activityCode: $activityCode'),
    };
  }

  int get _totalActiveElapsedMs =>
      state.persistedActiveElapsedMs + _sessionStopwatch.elapsedMilliseconds;

  void prepareInstructions(String activityCode) {
    _sessionStopwatch.reset();
    _trialStopwatch.reset();
    state = AssessmentSessionState(
      phase: SessionPhase.instructions,
      plan: AssessmentSessionState(phase: SessionPhase.idle).plan,
      persistedActiveElapsedMs: 0,
      errorMessage: null,
    );
    _pendingActivityCode = activityCode;
  }

  String? _pendingActivityCode;

  String? get pendingActivityCode =>
      state.plan?.activityCode ?? _pendingActivityCode;

  Future<void> startScoredSession({
    required String profileId,
    required String activityCode,
    required String localeUsed,
    bool assistedByCaregiver = false,
  }) async {
    final seed = _ref.read(trialSeedFactoryProvider)();
    final plan = buildPlan(activityCode, seed);
    final session = await _repo.createSession(
      profileId: profileId,
      plan: plan,
      localeUsed: localeUsed,
      assistedByCaregiver: assistedByCaregiver,
    );

    _pendingActivityCode = null;
    _sessionStopwatch
      ..reset()
      ..start();
    _trialStopwatch.reset();
    _ref.invalidate(recoverableSessionProvider);
    _ref.invalidate(sessionCountProvider);

    state = AssessmentSessionState(
      phase: SessionPhase.activeTrial,
      sessionId: session.id,
      plan: plan,
      remainingTrials: List<PlannedTrial>.from(plan.trials),
      persistedActiveElapsedMs: 0,
      trialSubmittedLocked: false,
      trialResetCounter: state.trialResetCounter + 1,
    );
  }

  Future<void> resumeSession(String sessionId) async {
    final session = await _repo.getSessionById(sessionId);
    if (session == null ||
        session.status == 'abandoned' ||
        session.status == 'completed' ||
        session.sessionPlanJson == null) {
      state = state.copyWith(
        phase: SessionPhase.idle,
        errorMessage: 'Session cannot be resumed.',
      );
      return;
    }

    final plan = SessionPlan.fromJsonString(session.sessionPlanJson!);
    final existing = await _repo.getSessionResponses(sessionId);
    final recordedKeys = existing.map((r) => r.trialKey).toSet();
    final remaining =
        plan.trials
            .where((trial) => !recordedKeys.contains(trial.trialKey))
            .toList();

    _sessionStopwatch.reset();
    _trialStopwatch.reset();

    if (remaining.isEmpty) {
      state = AssessmentSessionState(
        phase: SessionPhase.completing,
        sessionId: sessionId,
        plan: plan,
        remainingTrials: const [],
        persistedActiveElapsedMs: session.activeElapsedMs,
      );
      await _finalizeSession();
      return;
    }

    await _repo.updatePausedState(
      sessionId: sessionId,
      paused: false,
      activeElapsedMs: session.activeElapsedMs,
    );
    _sessionStopwatch.start();

    state = AssessmentSessionState(
      phase: SessionPhase.activeTrial,
      sessionId: sessionId,
      plan: plan,
      remainingTrials: remaining,
      persistedActiveElapsedMs: session.activeElapsedMs,
      trialResetCounter: state.trialResetCounter + 1,
    );
  }

  /// Transitions from instructions/practice into Trial 1 when plan is preloaded.
  void beginScoredTrials() {
    if (state.phase != SessionPhase.instructions || state.plan == null) return;
    _sessionStopwatch
      ..reset()
      ..start();
    _trialStopwatch.reset();

    state = state.copyWith(
      phase: SessionPhase.activeTrial,
      trialSubmittedLocked: false,
      trialResetCounter: state.trialResetCounter + 1,
    );
  }

  /// Called by the active trial widget when interactive response controls render.
  void startTrialResponseTimer() {
    if (state.phase != SessionPhase.activeTrial || state.trialSubmittedLocked) {
      return;
    }
    _trialStopwatch
      ..reset()
      ..start();
  }

  Future<void> pause() async {
    if (state.phase != SessionPhase.activeTrial || state.sessionId == null) {
      return;
    }
    _sessionStopwatch.stop();
    _trialStopwatch.stop();
    final elapsedNow = _totalActiveElapsedMs;
    _sessionStopwatch.reset();

    state = state.copyWith(
      phase: SessionPhase.paused,
      persistedActiveElapsedMs: elapsedNow,
    );

    await _repo.updatePausedState(
      sessionId: state.sessionId!,
      paused: true,
      activeElapsedMs: elapsedNow,
    );
  }

  Future<void> resumeFromPause() async {
    if (state.phase != SessionPhase.paused || state.sessionId == null) {
      return;
    }
    await _repo.updatePausedState(
      sessionId: state.sessionId!,
      paused: false,
      activeElapsedMs: state.persistedActiveElapsedMs,
    );
    _sessionStopwatch
      ..reset()
      ..start();
    _trialStopwatch.reset();

    // Restart interrupted trial cleanly from the beginning (no partial extra study time).
    state = state.copyWith(
      phase: SessionPhase.activeTrial,
      trialSubmittedLocked: false,
      trialResetCounter: state.trialResetCounter + 1,
    );
  }

  Future<void> submitTrialResponse({
    required bool isCorrect,
    required bool isMissed,
    required Map<String, Object?> payload,
    int? overrideResponseTimeMs,
  }) async {
    final trial = state.currentTrial;
    final sessionId = state.sessionId;
    if (trial == null ||
        sessionId == null ||
        state.phase != SessionPhase.activeTrial ||
        state.trialSubmittedLocked ||
        _busy) {
      return;
    }

    _busy = true;
    _trialStopwatch.stop();
    final rtMs =
        isMissed
            ? trial.responseWindowMs
            : (overrideResponseTimeMs ?? _trialStopwatch.elapsedMilliseconds);

    state = state.copyWith(trialSubmittedLocked: true, clearError: true);

    try {
      final elapsedNow = _totalActiveElapsedMs;
      await _repo.recordTrialResponse(
        sessionId: sessionId,
        input: TrialResponseInput(
          trialKey: trial.trialKey,
          sequenceOrder: trial.sequenceOrder,
          isCorrect: isCorrect,
          isMissed: isMissed,
          responseTimeMs: rtMs < 0 ? 0 : rtMs,
          payload: payload,
        ),
        activeElapsedMs: elapsedNow,
      );

      final nextRemaining = state.remainingTrials.skip(1).toList();
      if (nextRemaining.isEmpty) {
        _sessionStopwatch.stop();
        final finalElapsed = _totalActiveElapsedMs;
        state = state.copyWith(
          phase: SessionPhase.completing,
          remainingTrials: const [],
          persistedActiveElapsedMs: finalElapsed,
        );
        await _finalizeSession();
      } else {
        state = state.copyWith(
          phase: SessionPhase.activeTrial,
          remainingTrials: nextRemaining,
          trialSubmittedLocked: false,
          trialResetCounter: state.trialResetCounter + 1,
        );
      }
    } catch (e) {
      state = state.copyWith(
        trialSubmittedLocked: false,
        errorMessage: e.toString(),
      );
    } finally {
      _busy = false;
    }
  }

  Future<void> _finalizeSession() async {
    final sessionId = state.sessionId;
    if (sessionId == null) return;
    try {
      final bundle = await _repo.completeSession(
        sessionId: sessionId,
        completionTimeMs: state.persistedActiveElapsedMs,
      );
      _ref.invalidate(recoverableSessionProvider);
      _ref.invalidate(sessionCountProvider);
      _ref.invalidate(profileAnalysisProvider);
      state = state.copyWith(
        phase: SessionPhase.completed,
        completionBundle: bundle,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(
        phase: SessionPhase.completing,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> retryCompletion() => _finalizeSession();

  Future<void> abandonCurrentSession() async {
    final sessionId = state.sessionId;
    _sessionStopwatch.stop();
    _trialStopwatch.stop();
    final elapsedNow = _totalActiveElapsedMs;
    if (sessionId != null) {
      await _repo.abandonSession(
        sessionId: sessionId,
        activeElapsedMs: elapsedNow,
      );
      _ref.invalidate(recoverableSessionProvider);
      _ref.invalidate(sessionCountProvider);
      _ref.invalidate(profileAnalysisProvider);
    }
    state = state.copyWith(phase: SessionPhase.abandoned);
  }

  @override
  void dispose() {
    _sessionStopwatch.stop();
    _trialStopwatch.stop();
    super.dispose();
  }
}

final assessmentSessionControllerProvider = StateNotifierProvider.autoDispose<
  AssessmentSessionController,
  AssessmentSessionState
>((ref) {
  return AssessmentSessionController(
    ref.watch(assessmentRepositoryProvider),
    ref,
  );
});
