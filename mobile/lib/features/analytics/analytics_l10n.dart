import '../../core/l10n/app_localizations.dart';
import '../assessments/shared/assessment_l10n_helper.dart';
import '../assessments/shared/assessment_models.dart';
import 'analysis_result_model.dart';

/// Resolves language-independent M4 ExplanationItems into localized en/ur/sd text
/// with explicit Unicode LTR directional isolates around signed numbers in RTL locales.
abstract final class AnalyticsL10n {
  static String formatIsoNum(num? value, {int decimals = 1, bool signed = false}) {
    if (value == null) return '—';
    final d = value.toDouble();
    final absStr = d.abs().toStringAsFixed(decimals);
    final raw =
        signed
            ? (d > 0 ? '+$absStr' : (d < 0 ? '-$absStr' : absStr))
            : (d < 0 ? '-$absStr' : absStr);
    // Wrap numeric/signed tokens with Unicode LRI/PDI so signs stay left in RTL text.
    return '\u2066$raw\u2069';
  }

  static String formatIsoInt(num? value) {
    if (value == null) return '0';
    return '\u2066${value.toInt()}\u2069';
  }

  static String domainTitle(AppLocalizations l10n, String domainId) {
    return switch (domainId) {
      'memory' => l10n.domainMemoryTitle,
      'attention' => l10n.domainAttentionTitle,
      'executive' => l10n.domainExecutiveTitle,
      'visuospatial' => l10n.domainVisuospatialTitle,
      _ => domainId,
    };
  }

  static String metricLabel(AppLocalizations l10n, String metricId) {
    return switch (metricId) {
      'session.scheduled_accuracy_pct' => l10n.metricAccuracy,
      'session.attempted_accuracy_pct' => l10n.metricAccuracy,
      'session.median_rt_ms' => l10n.metricMedianRt,
      'session.mean_rt_ms' => l10n.metricMeanRt,
      'session.response_consistency_index' => l10n.metricConsistency,
      'mem_recall.mean_partial_recall_pct' => l10n.metricPartialRecall,
      'att_scan.mean_partial_hit_pct' => l10n.metricPartialRecall,
      'exec_switch.switch_cost_rt_ms' => l10n.metricSwitchCost,
      'exec_seq.positional_match_pct' => l10n.metricPositionalMatch,
      'exec_seq.first_response_latency_ms' => l10n.metricFirstResponseLatency,
      'vis_matrix.jaccard_overlap_pct' => l10n.metricPatternOverlap,
      'vis_matrix.partial_pattern_pct' => l10n.metricPatternOverlap,
      'vis_rot.mirror_error_count' => l10n.metricMirrorErrors,
      'vis_rot.disparity_delta_ms' => l10n.metricAngleDisparityDelta,
      _ => metricId,
    };
  }

  static String directionLabel(AppLocalizations l10n, String directionName) {
    return switch (directionName) {
      'increased' => l10n.dirIncreased,
      'decreased' => l10n.dirDecreased,
      'noMeaningfulDifference' => l10n.dirNoMeaningfulDiff,
      _ => directionName,
    };
  }

  static String resolveExplanation(AppLocalizations l10n, ExplanationItem item) {
    final p = item.measuredParameters;
    switch (item.templateKey) {
      case 'expSessionCompleted':
        return l10n.expSessionCompleted(
          formatIsoInt(p['attemptedCount'] as num?),
          formatIsoInt(p['scheduledCount'] as num?),
        );
      case 'expSessionCompletedWithTimeouts':
        return l10n.expSessionCompletedWithTimeouts(
          formatIsoInt(p['attemptedCount'] as num?),
          formatIsoInt(p['scheduledCount'] as num?),
          formatIsoInt(p['missedCount'] as num?),
        );
      case 'expSessionZeroValid':
        return l10n.expSessionZeroValid(
          formatIsoInt(p['scheduledCount'] as num?),
        );
      case 'expSessionIncomplete':
        return l10n.expSessionIncomplete('${p['status'] ?? 'incomplete'}');
      case 'expAccuracyDescriptive':
        return l10n.expAccuracyDescriptive(
          formatIsoNum(p['attemptedAccuracyPct'] as num?),
          formatIsoInt(p['attemptedCount'] as num?),
          formatIsoInt(p['correctCount'] as num?),
          formatIsoInt(p['scheduledCount'] as num?),
          formatIsoNum(p['scheduledAccuracyPct'] as num?),
        );
      case 'expRtSummary':
        return l10n.expRtSummary(
          formatIsoInt(p['validTimedCount'] as num?),
          formatIsoNum(p['meanRtMs'] as num?, decimals: 0),
          formatIsoNum(p['medianRtMs'] as num?, decimals: 0),
        );
      case 'expConsistencyAvailable':
        return l10n.expConsistencyAvailable(
          formatIsoInt(p['validTimedCount'] as num?),
          formatIsoNum(p['consistencyScore'] as num?),
        );
      case 'expMemoryPartialRecall':
        return l10n.expMemoryPartialRecall(
          formatIsoNum(p['meanPartialRecallPct'] as num?),
        );
      case 'expAttentionScanPartial':
        return l10n.expAttentionScanPartial(
          formatIsoInt(p['commissionErrors'] as num?),
          formatIsoNum(p['meanPartialHitPct'] as num?),
        );
      case 'expExecSwitchCost':
        return l10n.expExecSwitchCost(
          formatIsoNum(p['switchCostMs'] as num?, decimals: 0, signed: true),
        );
      case 'expExecSeqPositional':
        return l10n.expExecSeqPositional(
          formatIsoNum(p['positionalMatchPct'] as num?),
        );
      case 'expVisMatrixOverlap':
        return l10n.expVisMatrixOverlap(
          formatIsoNum(p['jaccardPct'] as num?),
          formatIsoNum(p['partialPatternPct'] as num?),
        );
      case 'expVisRotationErrors':
        return l10n.expVisRotationErrors(
          formatIsoInt(p['mirrorCount'] as num?),
          formatIsoInt(p['structuralCount'] as num?),
        );
      case 'expVisRotationDisparity':
        return l10n.expVisRotationDisparity(
          formatIsoNum(p['disparityDeltaMs'] as num?, decimals: 0, signed: true),
        );
      case 'expDomainPartialCoverage':
        return l10n.expDomainPartialCoverage(
          formatIsoInt(p['completedActivitiesCount'] as num?),
          domainTitle(l10n, '${p['domainId'] ?? ''}'),
          formatIsoInt(p['totalActivitiesCount'] as num?),
        );
      case 'expDomainFullCoverage':
        return l10n.expDomainFullCoverage(
          formatIsoInt(p['completedActivitiesCount'] as num?),
          domainTitle(l10n, '${p['domainId'] ?? ''}'),
          formatIsoInt(p['totalActivitiesCount'] as num?),
        );
      case 'expDomainEmpty':
        return l10n.expDomainEmpty(
          domainTitle(l10n, '${p['domainId'] ?? ''}'),
        );
      case 'expDomainMissingActivity':
        return l10n.expDomainMissingActivity(
          AssessmentL10n.activityTitle(
            l10n,
            '${p['missingActivityCode'] ?? ''}',
          ),
          domainTitle(l10n, '${p['domainId'] ?? ''}'),
        );
      case 'expLongitudinalDiffPct':
        return l10n.expLongitudinalDiffPct(
          formatIsoNum(p['absDelta'] as num?, signed: true),
          directionLabel(l10n, '${p['direction'] ?? ''}'),
          formatIsoNum(p['earlierValue'] as num?),
          formatIsoNum(p['laterValue'] as num?),
          metricLabel(l10n, '${p['metricId'] ?? ''}'),
        );
      case 'expLongitudinalDiffRt':
        return l10n.expLongitudinalDiffRt(
          formatIsoNum(p['absDelta'] as num?, decimals: 0, signed: true),
          directionLabel(l10n, '${p['direction'] ?? ''}'),
          formatIsoNum(p['earlierValue'] as num?, decimals: 0),
          formatIsoNum(p['laterValue'] as num?, decimals: 0),
          metricLabel(l10n, '${p['metricId'] ?? ''}'),
        );
      case 'expLongitudinalNoDiff':
        return l10n.expLongitudinalNoDiff(
          formatIsoNum(p['earlierValue'] as num?),
          formatIsoNum(p['laterValue'] as num?),
          metricLabel(l10n, '${p['metricId'] ?? ''}'),
        );
      case 'expInsufficientDataForMetric':
        return l10n.expInsufficientDataForMetric(
          metricLabel(l10n, '${p['metricId'] ?? ''}'),
          formatIsoInt(p['observedCount'] as num?),
          '${p['reasonCode'] ?? ''}',
          formatIsoInt(p['requiredMinimumCount'] as num?),
        );
      case 'expSessionsNotComparable':
        return l10n.expSessionsNotComparable(
          metricLabel(l10n, '${p['metricId'] ?? ''}'),
          '${p['reasonCode'] ?? ''}',
        );
      case 'expRepeatedExposureCaveat':
        return l10n.expRepeatedExposureCaveat(
          formatIsoInt(p['priorCompletedSessionCount'] as num?),
          formatIsoInt(p['priorSessionsWithRecordedTrialsCount'] as num?),
        );
      case 'expRepeatedExposureAssistedCaveat':
        return l10n.expRepeatedExposureAssistedCaveat(
          formatIsoInt(p['priorAssistedWithRecordedTrialsCount'] as num?),
          formatIsoInt(p['priorCompletedSessionCount'] as num?),
          formatIsoInt(p['priorSessionsWithRecordedTrialsCount'] as num?),
        );
      case 'expQualityCaregiverAssisted':
        return l10n.expQualityCaregiverAssisted;
      case 'expQualityInterruptionUnknown':
        return l10n.expQualityInterruptionUnknown;
      case 'expQualityMissingPlan':
        return l10n.expQualityMissingPlan(
          formatIsoInt(p['recordedCount'] as num?),
        );
      case 'expQualityFastRts':
        return l10n.expQualityFastRts(
          formatIsoInt(p['fastRtCount'] as num?),
        );
      case 'expQualityDurationMismatch':
        return l10n.expQualityDurationMismatch;
      default:
        return item.templateKey;
    }
  }

  /// Formats local date-time timestamp isolated with Unicode LRI/PDI markers.
  static String formatSessionTimestamp(int epochMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs).toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '\u2066${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}\u2069';
  }

  /// Formats an eligible [MetricObservation] or explicitly explains a withheld/unavailable state.
  static String formatMetricObservation(
    AppLocalizations l10n,
    MetricObservation? obs, {
    bool isDurationSeconds = false,
  }) {
    if (obs == null || !obs.isAvailable || obs.value == null) {
      final code = obs?.eligibility.reasonCode;
      if (obs != null &&
          (obs.metricId == 'session.mean_rt_ms' ||
              obs.metricId == 'session.median_rt_ms') &&
          code == AnalyticsConstants.eligNoValidRt) {
        return l10n.metricsNotAvailableRt;
      }
      return code != null
          ? '${l10n.analyticsMetricWithheld} ($code)'
          : l10n.analyticsMetricWithheld;
    }

    final val = obs.value!;
    if (isDurationSeconds) {
      return l10n.secondsUnit(formatIsoNum(val / 1000.0));
    }
    if (obs.unit == 'ms') {
      return l10n.millisecondsUnit(formatIsoNum(val, decimals: 0));
    }
    if (obs.unit == '%') {
      return '${formatIsoNum(val)}%';
    }
    if (obs.unit == 'trials') {
      return formatIsoInt(val);
    }
    if (obs.metricId == 'session.response_consistency_index') {
      return '${formatIsoNum(val)} / 100';
    }
    return formatIsoNum(val);
  }

  /// Extracts labeled key exploratory/partial activity metrics from [session].
  static List<({String label, String value, bool isExploratory})>
  activityHighlightMetrics(AppLocalizations l10n, SessionAnalytics session) {
    final act = session.activityAnalytics;
    if (act == null) return const [];
    final out = <({String label, String value, bool isExploratory})>[];

    void addMetric(String id) {
      final obs = act.metrics[id];
      if (obs == null) return;
      out.add((
        label: metricLabel(l10n, id),
        value: formatMetricObservation(l10n, obs),
        isExploratory: obs.isExploratory,
      ));
    }

    switch (session.activityCode) {
      case ActivityCodes.memoryObjectRecall:
        addMetric('mem_recall.mean_partial_recall_pct');
      case ActivityCodes.attentionTargetScan:
        addMetric('att_scan.mean_partial_hit_pct');
      case ActivityCodes.executiveCueSwitch:
        addMetric('exec_switch.switch_cost_rt_ms');
      case ActivityCodes.executiveStepSequencing:
        addMetric('exec_seq.positional_match_pct');
        addMetric('exec_seq.first_response_latency_ms');
      case ActivityCodes.visuospatialPatternMatrix:
        addMetric('vis_matrix.jaccard_overlap_pct');
      case ActivityCodes.visuospatialMentalRotation:
        addMetric('vis_rot.mirror_error_count');
        addMetric('vis_rot.disparity_delta_ms');
    }
    return out;
  }

  /// Localized descriptive explanation for supported M4 progress chart metrics.
  static String metricDescription(AppLocalizations l10n, String metricId) {
    return switch (metricId) {
      'session.scheduled_accuracy_pct' => l10n.progressDescAccuracy,
      'session.median_rt_ms' => l10n.progressDescMedianRt,
      'session.response_consistency_index' => l10n.progressDescConsistency,
      'mem_recall.mean_partial_recall_pct' => l10n.progressDescPartialRecall,
      'att_scan.mean_partial_hit_pct' => l10n.progressDescPartialScan,
      'exec_switch.switch_cost_rt_ms' => l10n.progressDescSwitchCost,
      'exec_seq.positional_match_pct' => l10n.progressDescPositional,
      'exec_seq.first_response_latency_ms' => l10n.progressDescFirstTap,
      'vis_matrix.jaccard_overlap_pct' => l10n.progressDescJaccard,
      'vis_rot.mirror_error_count' => l10n.progressDescMirrorErrors,
      'vis_rot.disparity_delta_ms' => l10n.progressDescDisparityDelta,
      _ => metricLabel(l10n, metricId),
    };
  }

  /// Localized unit label ensuring single-unit axis clarity.
  static String metricUnitLabel(AppLocalizations l10n, String unit) {
    return switch (unit) {
      '%' => l10n.progressUnitPercent,
      'ms' => l10n.progressUnitMs,
      'trials' => l10n.progressUnitTrials,
      _ => l10n.progressUnitScore,
    };
  }
}
