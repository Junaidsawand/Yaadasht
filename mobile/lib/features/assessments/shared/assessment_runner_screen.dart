import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers/app_providers.dart';
import '../attention/attention_rule_discrimination_view.dart';
import '../attention/attention_target_scan_view.dart';
import '../executive/executive_cue_switch_view.dart';
import '../executive/executive_step_sequencing_view.dart';
import '../memory/memory_object_recall_view.dart';
import '../memory/memory_pair_match_view.dart';
import '../visuospatial/visuospatial_mental_rotation_view.dart';
import '../visuospatial/visuospatial_pattern_matrix_view.dart';
import 'assessment_completion_screen.dart';
import 'assessment_instructions_screen.dart';
import 'assessment_l10n_helper.dart';
import 'assessment_models.dart';
import 'assessment_session_controller.dart';
import 'assessment_shell.dart';

/// Orchestrates instructions, active trial execution, pause/resume, recovery, and completion.
class AssessmentRunnerScreen extends ConsumerStatefulWidget {
  const AssessmentRunnerScreen({
    super.key,
    this.activityCode,
    this.resumeSessionId,
  });

  final String? activityCode;
  final String? resumeSessionId;

  @override
  ConsumerState<AssessmentRunnerScreen> createState() =>
      _AssessmentRunnerScreenState();
}

class _AssessmentRunnerScreenState
    extends ConsumerState<AssessmentRunnerScreen> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    if (_initialized || !mounted) return;
    _initialized = true;
    final controller = ref.read(assessmentSessionControllerProvider.notifier);

    if (widget.resumeSessionId != null) {
      await controller.resumeSession(widget.resumeSessionId!);
    } else if (widget.activityCode != null) {
      controller.prepareInstructions(widget.activityCode!);
    }
  }

  Widget _buildActiveActivityView(
    AssessmentSessionState state,
    AssessmentSessionController controller,
  ) {
    final trial = state.currentTrial!;
    final code = state.plan!.activityCode;

    Future<void> handleSubmit({
      required bool isCorrect,
      required Map<String, Object?> payload,
    }) {
      return controller.submitTrialResponse(
        isCorrect: isCorrect,
        isMissed: false,
        payload: payload,
      );
    }

    Future<void> handleTimeout(Map<String, Object?> payload) {
      return controller.submitTrialResponse(
        isCorrect: false,
        isMissed: true,
        payload: payload,
      );
    }

    return switch (code) {
      ActivityCodes.memoryObjectRecall => MemoryObjectRecallView(
        trial: trial,
        resetToken: state.trialResetCounter,
        locked: state.trialSubmittedLocked,
        onResponseReady: controller.startTrialResponseTimer,
        onSubmit: handleSubmit,
        onTimeout: handleTimeout,
      ),
      ActivityCodes.memoryPairMatch => MemoryPairMatchView(
        trial: trial,
        resetToken: state.trialResetCounter,
        locked: state.trialSubmittedLocked,
        onResponseReady: controller.startTrialResponseTimer,
        onSubmit: handleSubmit,
        onTimeout: handleTimeout,
      ),
      ActivityCodes.attentionTargetScan => AttentionTargetScanView(
        trial: trial,
        resetToken: state.trialResetCounter,
        locked: state.trialSubmittedLocked,
        onResponseReady: controller.startTrialResponseTimer,
        onSubmit: handleSubmit,
        onTimeout: handleTimeout,
      ),
      ActivityCodes.attentionRuleDiscrimination =>
        AttentionRuleDiscriminationView(
          trial: trial,
          resetToken: state.trialResetCounter,
          locked: state.trialSubmittedLocked,
          onResponseReady: controller.startTrialResponseTimer,
          onSubmit: handleSubmit,
          onTimeout: handleTimeout,
        ),
      ActivityCodes.executiveCueSwitch => ExecutiveCueSwitchView(
        trial: trial,
        resetToken: state.trialResetCounter,
        locked: state.trialSubmittedLocked,
        onResponseReady: controller.startTrialResponseTimer,
        onSubmit: handleSubmit,
        onTimeout: handleTimeout,
      ),
      ActivityCodes.executiveStepSequencing => ExecutiveStepSequencingView(
        trial: trial,
        resetToken: state.trialResetCounter,
        locked: state.trialSubmittedLocked,
        onResponseReady: controller.startTrialResponseTimer,
        onSubmit: handleSubmit,
        onTimeout: handleTimeout,
      ),
      ActivityCodes.visuospatialPatternMatrix => VisuospatialPatternMatrixView(
        trial: trial,
        resetToken: state.trialResetCounter,
        locked: state.trialSubmittedLocked,
        onResponseReady: controller.startTrialResponseTimer,
        onSubmit: handleSubmit,
        onTimeout: handleTimeout,
      ),
      ActivityCodes.visuospatialMentalRotation =>
        VisuospatialMentalRotationView(
          trial: trial,
          resetToken: state.trialResetCounter,
          locked: state.trialSubmittedLocked,
          onResponseReady: controller.startTrialResponseTimer,
          onSubmit: handleSubmit,
          onTimeout: handleTimeout,
        ),
      _ => const SizedBox.shrink(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(assessmentSessionControllerProvider);
    final controller = ref.read(assessmentSessionControllerProvider.notifier);
    final l10n = AppLocalizations.of(context);
    final activeProfile = ref.watch(activeProfileProvider);
    final locale = ref.watch(localeProvider);

    if (state.phase == SessionPhase.completed && state.completionBundle != null) {
      return AssessmentCompletionScreen(bundle: state.completionBundle!);
    }

    if (state.phase == SessionPhase.abandoned) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/assessments');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (state.phase == SessionPhase.completing) {
      return Scaffold(
        body: Center(
          child:
              state.errorMessage != null
                  ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.errorGenericLoad,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: controller.retryCompletion,
                          child: Text(l10n.retryAction),
                        ),
                      ],
                    ),
                  )
                  : const CircularProgressIndicator(),
        ),
      );
    }

    if (state.phase == SessionPhase.instructions && widget.activityCode != null) {
      return AssessmentInstructionsScreen(
        activityCode: widget.activityCode!,
        onBeginActivity: (assistedByCaregiver) async {
          if (activeProfile == null) {
            if (mounted) context.go('/profiles');
            return;
          }
          await controller.startScoredSession(
            profileId: activeProfile.id,
            activityCode: widget.activityCode!,
            localeUsed: locale.languageCode,
            assistedByCaregiver: assistedByCaregiver,
          );
        },
      );
    }

    if ((state.phase == SessionPhase.activeTrial ||
            state.phase == SessionPhase.paused) &&
        state.plan != null &&
        state.currentTrial != null) {
      return AssessmentShell(
        title: AssessmentL10n.activityTitle(l10n, state.plan!.activityCode),
        currentStep: state.currentStepNumber,
        totalSteps: state.totalTrials,
        isPaused: state.phase == SessionPhase.paused,
        onPause: controller.pause,
        onResume: controller.resumeFromPause,
        onAbandon: controller.abandonCurrentSession,
        child: _buildActiveActivityView(state, controller),
      );
    }

    if (state.errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.assessmentsTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(l10n.errorGenericLoad, textAlign: TextAlign.center),
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: () => context.go('/assessments'),
                  child: Text(l10n.backToActivitiesAction),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
