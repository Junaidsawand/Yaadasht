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
}
