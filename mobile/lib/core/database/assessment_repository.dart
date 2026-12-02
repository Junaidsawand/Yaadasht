import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../features/analytics/feature_extractor.dart';
import '../../features/assessments/shared/assessment_models.dart';
import 'app_database.dart';

/// Bundle returned on idempotent session completion.
class SessionCompletionBundle {
  const SessionCompletionBundle({
    required this.session,
    required this.features,
    required this.analysis,
  });

  final AssessmentSessionRecord session;
  final PerformanceFeatureRecord features;
  final AnalysisResultRecord analysis;
}

/// Persists assessment sessions, trial responses, crash-recovery state, and extracted features.
class AssessmentRepository {
  AssessmentRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<AssessmentSessionRecord> createSession({
    required String profileId,
    required SessionPlan plan,
    required String localeUsed,
    bool assistedByCaregiver = false,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    final domain = ActivityCodes.domainFor(plan.activityCode);

    await _db
        .into(_db.assessmentSessions)
        .insert(
          AssessmentSessionsCompanion.insert(
            id: id,
            profileId: profileId,
            assessmentTypeId: domain,
            activityCode: Value(plan.activityCode),
            activityVersion: Value(plan.activityVersion),
            trialSeed: Value(plan.trialSeed),
            sessionPlanJson: Value(plan.toJsonString()),
            activeElapsedMs: const Value(0),
            localeUsed: localeUsed,
            assistedByCaregiver: Value(assistedByCaregiver),
            status: const Value('in_progress'),
            startedAt: now,
          ),
        );

    return (_db.select(_db.assessmentSessions)
      ..where((t) => t.id.equals(id))).getSingle();
  }

  Future<AssessmentSessionRecord?> getSessionById(String sessionId) {
    return (_db.select(_db.assessmentSessions)
      ..where((t) => t.id.equals(sessionId))).getSingleOrNull();
  }

  /// Returns the latest recoverable session (`in_progress` or `paused`); never abandoned/completed.
  Future<AssessmentSessionRecord?> getRecoverableSession(String profileId) {
    return (_db.select(_db.assessmentSessions)
          ..where(
            (t) =>
                t.profileId.equals(profileId) &
                t.status.isIn(const ['in_progress', 'paused']),
          )
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.startedAt, mode: OrderingMode.desc),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<List<AssessmentResponseRecord>> getSessionResponses(String sessionId) {
    return (_db.select(_db.assessmentSessions)
          ..where((t) => t.id.equals(sessionId)))
        .getSingleOrNull()
        .then((_) async {
          return (_db.select(_db.assessmentResponses)
                ..where((t) => t.sessionId.equals(sessionId))
                ..orderBy([(t) => OrderingTerm.asc(t.sequenceOrder)]))
              .get();
        });
  }

  /// Persists one trial response and updated activeElapsedMs inside a transaction.
  /// Rejects duplicate (sessionId, trialKey) or terminal (completed/abandoned) sessions.
  Future<void> recordTrialResponse({
    required String sessionId,
    required TrialResponseInput input,
    required int activeElapsedMs,
  }) async {
    await _db.transaction(() async {
      final session =
          await (_db.select(_db.assessmentSessions)
            ..where((t) => t.id.equals(sessionId))).getSingleOrNull();
      if (session == null) {
        throw StateError('Session $sessionId does not exist.');
      }
      if (session.status == 'completed' || session.status == 'abandoned') {
        throw StateError(
          'Cannot record response on terminal session status: ${session.status}.',
        );
      }

      await _db
          .into(_db.assessmentResponses)
          .insert(
            AssessmentResponsesCompanion.insert(
              id: _uuid.v4(),
              sessionId: sessionId,
              trialKey: input.trialKey,
              sequenceOrder: input.sequenceOrder,
              attemptNumber: Value(input.attemptNumber),
              isCorrect: input.isCorrect,
              isMissed: Value(input.isMissed),
              responseTimeMs: input.responseTimeMs,
              responsePayloadJson: Value(jsonEncode(input.payload)),
              respondedAt: DateTime.now().millisecondsSinceEpoch,
            ),
          );

      await (_db.update(_db.assessmentSessions)
        ..where((t) => t.id.equals(sessionId))).write(
        AssessmentSessionsCompanion(
          activeElapsedMs: Value(activeElapsedMs),
          status: const Value('in_progress'),
        ),
      );
    });
  }

  Future<void> updatePausedState({
    required String sessionId,
    required bool paused,
    required int activeElapsedMs,
  }) async {
    await _db.transaction(() async {
      final session =
          await (_db.select(_db.assessmentSessions)
            ..where((t) => t.id.equals(sessionId))).getSingleOrNull();
      if (session == null) {
        throw StateError('Session $sessionId does not exist.');
      }
      if (session.status == 'completed' || session.status == 'abandoned') {
        throw StateError(
          'Cannot transition terminal session status: ${session.status}.',
        );
      }
      await (_db.update(_db.assessmentSessions)
        ..where((t) => t.id.equals(sessionId))).write(
        AssessmentSessionsCompanion(
          status: Value(paused ? 'paused' : 'in_progress'),
          activeElapsedMs: Value(activeElapsedMs),
        ),
      );
    });
  }

  Future<void> abandonSession({
    required String sessionId,
    required int activeElapsedMs,
  }) async {
    await _db.transaction(() async {
      final session =
          await (_db.select(_db.assessmentSessions)
            ..where((t) => t.id.equals(sessionId))).getSingleOrNull();
      if (session == null) return;
      if (session.status == 'completed') {
        throw StateError('Cannot abandon an already completed session.');
      }
      if (session.status == 'abandoned') return;

      await (_db.update(_db.assessmentSessions)
        ..where((t) => t.id.equals(sessionId))).write(
        AssessmentSessionsCompanion(
          status: const Value('abandoned'),
          activeElapsedMs: Value(activeElapsedMs),
        ),
      );
    });
  }

  /// Idempotent completion: computes features & analysis once and updates session atomically.
  Future<SessionCompletionBundle> completeSession({
    required String sessionId,
    required int completionTimeMs,
  }) async {
    return _db.transaction(() async {
      final session =
          await (_db.select(_db.assessmentSessions)
            ..where((t) => t.id.equals(sessionId))).getSingleOrNull();
      if (session == null) {
        throw StateError('Session $sessionId does not exist.');
      }
      if (session.status == 'abandoned') {
        throw StateError('Abandoned session $sessionId cannot be completed.');
      }

      final existingFeatures =
          await (_db.select(_db.performanceFeatures)
            ..where((t) => t.sessionId.equals(sessionId))).getSingleOrNull();
      final existingAnalysis =
          await (_db.select(_db.analysisResults)
            ..where((t) => t.sessionId.equals(sessionId))).getSingleOrNull();

      if (session.status == 'completed' &&
          existingFeatures != null &&
          existingAnalysis != null) {
        return SessionCompletionBundle(
          session: session,
          features: existingFeatures,
          analysis: existingAnalysis,
        );
      }

      final responses =
          await (_db.select(_db.assessmentResponses)
                ..where((t) => t.sessionId.equals(sessionId))
                ..orderBy([(t) => OrderingTerm.asc(t.sequenceOrder)]))
              .get();

      final totalTrials =
          session.sessionPlanJson != null
              ? SessionPlan.fromJsonString(session.sessionPlanJson!).trials.length
              : responses.length;

      final effectiveCompletionMs =
          completionTimeMs >= session.activeElapsedMs
              ? completionTimeMs
              : session.activeElapsedMs;

      final extracted = FeatureExtractor.extract(
        activityCode: session.activityCode,
        activityVersion: session.activityVersion,
        totalScheduledTrials: totalTrials,
        responses: responses,
        completionTimeMs: effectiveCompletionMs,
      );

      final now = DateTime.now().millisecondsSinceEpoch;
      final featureId = existingFeatures?.id ?? _uuid.v4();
      if (existingFeatures == null) {
        await _db
            .into(_db.performanceFeatures)
            .insert(
              PerformanceFeaturesCompanion.insert(
                id: featureId,
                sessionId: sessionId,
                correctCount: extracted.correctCount,
                incorrectCount: extracted.incorrectCount,
                missedCount: extracted.missedCount,
                validTimedResponseCount: Value(
                  extracted.validTimedResponseCount,
                ),
                accuracyPct: extracted.accuracyPct,
                meanRtMs: extracted.meanRtMs,
                medianRtMs: extracted.medianRtMs,
                rtStdMs: extracted.rtStdMs,
                completionTimeMs: extracted.completionTimeMs,
                responseConsistencyIndex: extracted.responseConsistencyIndex,
                computedAt: now,
              ),
            );
      }

      final analysisId = existingAnalysis?.id ?? _uuid.v4();
      if (existingAnalysis == null) {
        await _db
            .into(_db.analysisResults)
            .insert(
              AnalysisResultsCompanion.insert(
                id: analysisId,
                sessionId: sessionId,
                featureId: featureId,
                summaryBand: extracted.summaryBand,
                explanationJson: extracted.explanationJson,
                engineVersion: FeatureExtractor.engineVersion,
                createdAt: now,
              ),
            );
      }

      await (_db.update(_db.assessmentSessions)
        ..where((t) => t.id.equals(sessionId))).write(
        AssessmentSessionsCompanion(
          status: const Value('completed'),
          completedAt: Value(session.completedAt ?? now),
          activeElapsedMs: Value(effectiveCompletionMs),
          totalDurationMs: Value(effectiveCompletionMs),
        ),
      );

      final updatedSession =
          await (_db.select(_db.assessmentSessions)
            ..where((t) => t.id.equals(sessionId))).getSingle();
      final savedFeatures =
          await (_db.select(_db.performanceFeatures)
            ..where((t) => t.sessionId.equals(sessionId))).getSingle();
      final savedAnalysis =
          await (_db.select(_db.analysisResults)
            ..where((t) => t.sessionId.equals(sessionId))).getSingle();

      return SessionCompletionBundle(
        session: updatedSession,
        features: savedFeatures,
        analysis: savedAnalysis,
      );
    });
  }

  Future<SessionCompletionBundle?> getCompletedBundle(String sessionId) async {
    final session = await getSessionById(sessionId);
    if (session == null || session.status != 'completed') return null;
    final features =
        await (_db.select(_db.performanceFeatures)
          ..where((t) => t.sessionId.equals(sessionId))).getSingleOrNull();
    final analysis =
        await (_db.select(_db.analysisResults)
          ..where((t) => t.sessionId.equals(sessionId))).getSingleOrNull();
    if (features == null || analysis == null) return null;
    return SessionCompletionBundle(
      session: session,
      features: features,
      analysis: analysis,
    );
  }
}
