import 'analysis_result_model.dart';

/// Evaluates deterministic metric eligibility rules across session, activity, and contrast metrics.
abstract final class MetricEligibilityEvaluator {
  static MetricEligibility build({
    required String metricId,
    required DataQualityReport report,
    required int validObservationCount,
    required int requiredMinimumObservations,
    bool requiresCompletedSession = true,
    bool requiresVerifiedPlan = false,
    bool blockedByMalformedPayload = false,
    String? customIneligibleReasonCode,
    List<String> extraWarnings = const [],
  }) {
    if (requiresCompletedSession && report.sessionStatus != 'completed') {
      return MetricEligibility(
        metricId: metricId,
        status: EligibilityStatus.ineligible,
        validObservationCount: validObservationCount,
        requiredMinimumObservations: requiredMinimumObservations,
        reasonCode: AnalyticsConstants.eligSessionNotCompleted,
      );
    }

    if (report.hasCode(AnalyticsConstants.dqInvalidActivityCode) ||
        report.hasCode(AnalyticsConstants.dqUnsupportedActivityVersion) ||
        report.hasCode(AnalyticsConstants.dqDuplicateTrialResponse) ||
        report.hasCode(AnalyticsConstants.dqUnknownTrialKey)) {
      return MetricEligibility(
        metricId: metricId,
        status: EligibilityStatus.ineligible,
        validObservationCount: validObservationCount,
        requiredMinimumObservations: requiredMinimumObservations,
        reasonCode: AnalyticsConstants.eligSessionBlocked,
      );
    }

    if (requiresVerifiedPlan && !report.planVerified) {
      return MetricEligibility(
        metricId: metricId,
        status: EligibilityStatus.withheld,
        validObservationCount: validObservationCount,
        requiredMinimumObservations: requiredMinimumObservations,
        reasonCode: AnalyticsConstants.eligMissingPlanRequired,
      );
    }

    if (blockedByMalformedPayload) {
      return MetricEligibility(
        metricId: metricId,
        status: EligibilityStatus.withheld,
        validObservationCount: validObservationCount,
        requiredMinimumObservations: requiredMinimumObservations,
        reasonCode: AnalyticsConstants.eligMalformedPayloadBlocksMetric,
      );
    }

    if (customIneligibleReasonCode != null) {
      return MetricEligibility(
        metricId: metricId,
        status: EligibilityStatus.withheld,
        validObservationCount: validObservationCount,
        requiredMinimumObservations: requiredMinimumObservations,
        reasonCode: customIneligibleReasonCode,
      );
    }

    if (validObservationCount < requiredMinimumObservations) {
      return MetricEligibility(
        metricId: metricId,
        status: EligibilityStatus.withheld,
        validObservationCount: validObservationCount,
        requiredMinimumObservations: requiredMinimumObservations,
        reasonCode: _defaultShortfallCode(metricId),
      );
    }

    final warnings = <String>{...extraWarnings};
    if (!report.planVerified) {
      warnings.add(AnalyticsConstants.dqMissingSessionPlan);
    }
    if (report.implicitMissingTrialCount > 0 &&
        !warnings.contains(AnalyticsConstants.eligWarnRecordedSubsetOnly)) {
      warnings.add(AnalyticsConstants.eligWarnImplicitMissesIncluded);
    }
    if (report.assistedByCaregiver) {
      warnings.add(AnalyticsConstants.dqContextCaregiverAssisted);
    }

    if (warnings.isNotEmpty) {
      final sorted = warnings.toList()..sort();
      return MetricEligibility(
        metricId: metricId,
        status: EligibilityStatus.eligibleWithWarnings,
        validObservationCount: validObservationCount,
        requiredMinimumObservations: requiredMinimumObservations,
        reasonCode: sorted.first,
        warningCodes: sorted,
      );
    }

    return MetricEligibility(
      metricId: metricId,
      status: EligibilityStatus.eligible,
      validObservationCount: validObservationCount,
      requiredMinimumObservations: requiredMinimumObservations,
      reasonCode: AnalyticsConstants.eligOk,
    );
  }

  static String _defaultShortfallCode(String metricId) {
    if (metricId == 'session.mean_rt_ms' || metricId == 'session.median_rt_ms') {
      return AnalyticsConstants.eligNoValidRt;
    }
    if (metricId == 'session.rt_std_ms' ||
        metricId == 'session.response_consistency_index') {
      return AnalyticsConstants.eligInsufficientRtForDispersion;
    }
    if (metricId == 'session.attempted_accuracy_pct' ||
        metricId.contains('rate_attempted')) {
      return AnalyticsConstants.eligZeroAttempts;
    }
    if (metricId.contains('share_of_errors')) {
      return AnalyticsConstants.eligZeroErrorsForShare;
    }
    if (metricId == 'exec_switch.switch_cost_rt_ms') {
      return AnalyticsConstants.eligInsufficientContrastRts;
    }
    if (metricId == 'vis_rot.disparity_delta_ms') {
      return AnalyticsConstants.eligInsufficientAngleBins;
    }
    return AnalyticsConstants.eligZeroScheduledTrials;
  }
}
