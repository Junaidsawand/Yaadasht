import '../../../core/l10n/app_localizations.dart';
import 'assessment_models.dart';

/// Maps assessment activity codes, catalog items, and summary bands to AppLocalizations.
abstract final class AssessmentL10n {
  static String activityTitle(AppLocalizations l10n, String activityCode) {
    return switch (activityCode) {
      ActivityCodes.memoryObjectRecall => l10n.activityMemoryRecallTitle,
      ActivityCodes.memoryPairMatch => l10n.activityMemoryPairTitle,
      ActivityCodes.attentionTargetScan => l10n.activityAttentionScanTitle,
      ActivityCodes.attentionRuleDiscrimination =>
        l10n.activityAttentionRuleTitle,
      ActivityCodes.executiveCueSwitch => l10n.activityExecSwitchTitle,
      ActivityCodes.executiveStepSequencing => l10n.activityExecSeqTitle,
      ActivityCodes.visuospatialPatternMatrix => l10n.activityVisMatrixTitle,
      ActivityCodes.visuospatialMentalRotation => l10n.activityVisRotateTitle,
      _ => activityCode,
    };
  }

  static String activityDescription(
    AppLocalizations l10n,
    String activityCode,
  ) {
    return switch (activityCode) {
      ActivityCodes.memoryObjectRecall => l10n.activityMemoryRecallDesc,
      ActivityCodes.memoryPairMatch => l10n.activityMemoryPairDesc,
      ActivityCodes.attentionTargetScan => l10n.activityAttentionScanDesc,
      ActivityCodes.attentionRuleDiscrimination =>
        l10n.activityAttentionRuleDesc,
      ActivityCodes.executiveCueSwitch => l10n.activityExecSwitchDesc,
      ActivityCodes.executiveStepSequencing => l10n.activityExecSeqDesc,
      ActivityCodes.visuospatialPatternMatrix => l10n.activityVisMatrixDesc,
      ActivityCodes.visuospatialMentalRotation => l10n.activityVisRotateDesc,
      _ => activityCode,
    };
  }

  static String activityInstructions(
    AppLocalizations l10n,
    String activityCode,
  ) {
    return switch (activityCode) {
      ActivityCodes.memoryObjectRecall => l10n.activityMemoryRecallInst,
      ActivityCodes.memoryPairMatch => l10n.activityMemoryPairInst,
      ActivityCodes.attentionTargetScan => l10n.activityAttentionScanInst,
      ActivityCodes.attentionRuleDiscrimination =>
        l10n.activityAttentionRuleInst,
      ActivityCodes.executiveCueSwitch => l10n.activityExecSwitchInst,
      ActivityCodes.executiveStepSequencing => l10n.activityExecSeqInst,
      ActivityCodes.visuospatialPatternMatrix => l10n.activityVisMatrixInst,
      ActivityCodes.visuospatialMentalRotation => l10n.activityVisRotateInst,
      _ => activityCode,
    };
  }

  static String objectLabel(AppLocalizations l10n, String objectId) {
    return switch (objectId) {
      'cup' => l10n.objectCup,
      'key' => l10n.objectKey,
      'book' => l10n.objectBook,
      'lamp' => l10n.objectLamp,
      'clock' => l10n.objectClock,
      'apple' => l10n.objectApple,
      'spoon' => l10n.objectSpoon,
      'umbrella' => l10n.objectUmbrella,
      _ => objectId,
    };
  }

  static String summaryBandText(AppLocalizations l10n, String summaryBand) {
    return switch (summaryBand) {
      'session_completed_all_responded' => l10n.summaryBandAllResponded,
      'session_completed_with_timeouts' => l10n.summaryBandWithTimeouts,
      'session_zero_timed_responses' => l10n.summaryBandZeroTimed,
      _ => summaryBand,
    };
  }

  static String ruleText(AppLocalizations l10n, String ruleType) {
    return switch (ruleType) {
      'equals_five' => l10n.ruleEqualsFive,
      'identical_pair' => l10n.ruleIdenticalPair,
      'ascending_plus_one' => l10n.ruleAscendingPlusOne,
      _ => ruleType,
    };
  }

  static String seqRuleText(AppLocalizations l10n, String ruleType) {
    return switch (ruleType) {
      'ascending' => l10n.seqRuleAscending,
      'descending' => l10n.seqRuleDescending,
      'filtered_ascending' => l10n.seqRuleFilteredAscending,
      _ => ruleType,
    };
  }
}
