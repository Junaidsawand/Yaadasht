import '../assessments/shared/assessment_models.dart';
import 'analysis_result_model.dart';

/// Explicit state of historical progress visualization for one activity & metric.
enum ProgressTrendState {
  noRecordedSessions,
  allSessionsExcluded,
  noComparableSessions,
  singleEligibleSession,
  metricMissingOrWithheld,
  comparableTrendAvailable,
}

/// One valid, eligible, cohort-matched historical session point for charting.
class ProgressChartPoint {
  const ProgressChartPoint({
    required this.sessionId,
    required this.sequenceNumber,
    required this.startedAtEpochMs,
    required this.shortDateLabel,
    required this.value,
    required this.observation,
    required this.assistedByCaregiver,
    required this.hasWarnings,
    required this.cohortKey,
  });

  final String sessionId;
  final int sequenceNumber;
  final int startedAtEpochMs;
  final String shortDateLabel;
  final double value;
  final MetricObservation observation;
  final bool assistedByCaregiver;
  final bool hasWarnings;
  final String cohortKey;
}

/// Read-only view model selecting strictly M4-comparable points without recalculation.
class ActivityProgressSeries {
  const ActivityProgressSeries({
    required this.activityCode,
    required this.metricId,
    required this.state,
    required this.points,
    required this.totalRecordedCount,
    required this.incompleteOrBlockedCount,
    required this.otherCohortMismatchCount,
    required this.withheldInCohortCount,
    this.withheldReasonCode,
    this.incomparabilityReasonCode,
    required this.comparisonWarnings,
    required this.targetExplanations,
    required this.unit,
    required this.isExploratory,
  });

  final String activityCode;
  final String metricId;
  final ProgressTrendState state;
  final List<ProgressChartPoint> points;
  final int totalRecordedCount;
  final int incompleteOrBlockedCount;
  final int otherCohortMismatchCount;
  final int withheldInCohortCount;
  final String? withheldReasonCode;
  final String? incomparabilityReasonCode;
  final List<String> comparisonWarnings;
  final List<ExplanationItem> targetExplanations;
  final String unit;
  final bool isExploratory;

  int get totalExcludedCount =>
      incompleteOrBlockedCount + otherCohortMismatchCount + withheldInCohortCount;
}

/// Selects historical metric series directly from [DeterministicProfileAnalysis]
/// respecting M4 `cfg_v1` cohort rules, eligibility, and incomparability gates.
abstract final class ProgressVisualizationSelector {
  static const List<String> orderedActivityCodes = [
    ActivityCodes.memoryObjectRecall,
    ActivityCodes.memoryPairMatch,
    ActivityCodes.attentionTargetScan,
    ActivityCodes.attentionRuleDiscrimination,
    ActivityCodes.executiveCueSwitch,
    ActivityCodes.executiveStepSequencing,
    ActivityCodes.visuospatialPatternMatrix,
    ActivityCodes.visuospatialMentalRotation,
  ];

  static const List<String> _commonMetricIds = [
    'session.scheduled_accuracy_pct',
    'session.median_rt_ms',
    'session.response_consistency_index',
  ];

  /// Returns metrics explicitly produced and exposed by M4 for [activityCode].
  static List<String> supportedMetricIdsFor(String activityCode) {
    return switch (activityCode) {
      ActivityCodes.memoryObjectRecall => const [
        ..._commonMetricIds,
        'mem_recall.mean_partial_recall_pct',
      ],
      ActivityCodes.attentionTargetScan => const [
        ..._commonMetricIds,
        'att_scan.mean_partial_hit_pct',
      ],
      ActivityCodes.executiveCueSwitch => const [
        ..._commonMetricIds,
        'exec_switch.switch_cost_rt_ms',
      ],
      ActivityCodes.executiveStepSequencing => const [
        ..._commonMetricIds,
        'exec_seq.positional_match_pct',
        'exec_seq.first_response_latency_ms',
      ],
      ActivityCodes.visuospatialPatternMatrix => const [
        ..._commonMetricIds,
        'vis_matrix.jaccard_overlap_pct',
      ],
      ActivityCodes.visuospatialMentalRotation => const [
        ..._commonMetricIds,
        'vis_rot.mirror_error_count',
        'vis_rot.disparity_delta_ms',
      ],
      _ => _commonMetricIds,
    };
  }

  /// Picks the most recently recorded activity if available, otherwise M1 recall.
  static String defaultActivityCode(DeterministicProfileAnalysis payload) {
    if (payload.sessionAnalyses.isNotEmpty) {
      return payload.sessionAnalyses.last.activityCode;
    }
    return orderedActivityCodes.first;
  }

  /// Selects comparable chart points and exclusion breakdowns from existing M4 output.
  static ActivityProgressSeries selectSeries(
    DeterministicProfileAnalysis payload, {
    required String activityCode,
    required String metricId,
  }) {
    final allSessions = payload.sessionAnalyses
        .where((s) => s.activityCode == activityCode)
        .toList(growable: false);

    final isExploratory = _isExploratoryMetric(activityCode, metricId);
    final defaultUnit = _defaultUnit(metricId);

    if (allSessions.isEmpty) {
      return ActivityProgressSeries(
        activityCode: activityCode,
        metricId: metricId,
        state: ProgressTrendState.noRecordedSessions,
        points: const [],
        totalRecordedCount: 0,
        incompleteOrBlockedCount: 0,
        otherCohortMismatchCount: 0,
        withheldInCohortCount: 0,
        comparisonWarnings: const [],
        targetExplanations: const [],
        unit: defaultUnit,
        isExploratory: isExploratory,
      );
    }

    // Completed, unblocked sessions with verified session plan and valid cfg_v1 cohort.
    final validConfigSessions = <SessionAnalytics>[];
    var incompleteOrBlockedCount = 0;

    for (final s in allSessions) {
      final isValidConfig =
          s.dataQuality.sessionStatus == 'completed' &&
          !s.dataQuality.hasBlockingErrors &&
          s.dataQuality.planVerified &&
          s.configSignature.configSignatureValid &&
          s.configSignature.cohortKey != null;
      if (isValidConfig) {
        validConfigSessions.add(s);
      } else {
        incompleteOrBlockedCount++;
      }
    }

    if (validConfigSessions.isEmpty) {
      return ActivityProgressSeries(
        activityCode: activityCode,
        metricId: metricId,
        state: ProgressTrendState.allSessionsExcluded,
        points: const [],
        totalRecordedCount: allSessions.length,
        incompleteOrBlockedCount: incompleteOrBlockedCount,
        otherCohortMismatchCount: 0,
        withheldInCohortCount: 0,
        comparisonWarnings: const [],
        targetExplanations: const [],
        unit: defaultUnit,
        isExploratory: isExploratory,
      );
    }

    // M4 LongitudinalAnalyzer always anchors to the latest valid cfg_v1 cohort.
    final targetAnchor = validConfigSessions.last;
    final targetCohortKey = targetAnchor.configSignature.cohortKey!;

    final sameCohortSessions = <SessionAnalytics>[];
    var otherCohortMismatchCount = 0;
    for (final s in validConfigSessions) {
      if (s.configSignature.cohortKey == targetCohortKey) {
        sameCohortSessions.add(s);
      } else {
        otherCohortMismatchCount++;
      }
    }

    final points = <ProgressChartPoint>[];
    var withheldInCohortCount = 0;
    String? latestWithheldReason;
    String resolvedUnit = defaultUnit;
    bool resolvedExploratory = isExploratory;

    for (final s in sameCohortSessions) {
      final obs = s.metricById(metricId);
      if (obs != null) {
        resolvedUnit = obs.unit;
        resolvedExploratory = obs.isExploratory;
      }
      if (obs != null &&
          obs.isAvailable &&
          obs.value != null &&
          obs.value!.isFinite) {
        final hasWarnings =
            s.assistedByCaregiver ||
            obs.eligibility.warningCodes.isNotEmpty ||
            s.dataQuality.issues.any(
              (i) => i.severity != DataQualitySeverity.info,
            );
        points.add(
          ProgressChartPoint(
            sessionId: s.sessionId,
            sequenceNumber: points.length + 1,
            startedAtEpochMs: s.startedAtEpochMs,
            shortDateLabel: _formatShortDate(s.startedAtEpochMs),
            value: obs.value!,
            observation: obs,
            assistedByCaregiver: s.assistedByCaregiver,
            hasWarnings: hasWarnings,
            cohortKey: targetCohortKey,
          ),
        );
      } else {
        withheldInCohortCount++;
        latestWithheldReason =
            obs?.eligibility.reasonCode ?? latestWithheldReason;
      }
    }

    // Pull authoritative comparability reasons & warnings emitted by M4 for this metric.
    final metricComparisons =
        (payload.comparisonsByActivity[activityCode] ?? const [])
            .where((c) => c.metricId == metricId)
            .toList(growable: false);

    final warnings = <String>{};
    String? incomparabilityReason;
    for (final c in metricComparisons) {
      warnings.addAll(c.warningCodes);
      if (c.comparability == ComparabilityStatus.notComparable &&
          c.incomparabilityReasonCode != null &&
          c.incomparabilityReasonCode !=
              AnalyticsConstants.cmpNoPriorComparableSession) {
        incomparabilityReason ??= c.incomparabilityReasonCode;
      }
    }

    final targetExplanations = targetAnchor.explanations
        .where(
          (e) =>
              e.category == 'repeated_exposure_caveat' ||
              e.category == 'quality_warning' ||
              e.category == 'caregiver_context',
        )
        .toList(growable: false);

    final ProgressTrendState state;
    if (points.isEmpty) {
      state = ProgressTrendState.metricMissingOrWithheld;
    } else if (points.length == 1) {
      if (otherCohortMismatchCount > 0 ||
          incomparabilityReason ==
              AnalyticsConstants.cmpConfigSignatureMismatch ||
          incomparabilityReason ==
              AnalyticsConstants.cmpIncompatibleActivityVersion) {
        state = ProgressTrendState.noComparableSessions;
      } else {
        state = ProgressTrendState.singleEligibleSession;
      }
    } else {
      state = ProgressTrendState.comparableTrendAvailable;
    }

    return ActivityProgressSeries(
      activityCode: activityCode,
      metricId: metricId,
      state: state,
      points: List<ProgressChartPoint>.unmodifiable(points),
      totalRecordedCount: allSessions.length,
      incompleteOrBlockedCount: incompleteOrBlockedCount,
      otherCohortMismatchCount: otherCohortMismatchCount,
      withheldInCohortCount: withheldInCohortCount,
      withheldReasonCode: latestWithheldReason,
      incomparabilityReasonCode: incomparabilityReason,
      comparisonWarnings: warnings.toList()..sort(),
      targetExplanations: targetExplanations,
      unit: resolvedUnit,
      isExploratory: resolvedExploratory,
    );
  }

  static String _formatShortDate(int epochMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs).toLocal();
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '\u2066$m/$d\u2069';
  }

  static bool _isExploratoryMetric(String activityCode, String metricId) {
    return metricId == 'exec_switch.switch_cost_rt_ms' ||
        metricId == 'exec_seq.positional_match_pct' ||
        metricId == 'exec_seq.first_response_latency_ms' ||
        metricId == 'vis_rot.disparity_delta_ms' ||
        (activityCode == ActivityCodes.executiveCueSwitch &&
            metricId.startsWith('exec_switch.')) ||
        (activityCode == ActivityCodes.executiveStepSequencing &&
            metricId.startsWith('exec_seq.'));
  }

  static String _defaultUnit(String metricId) {
    if (metricId.endsWith('_ms')) return 'ms';
    if (metricId.endsWith('_pct')) return '%';
    if (metricId.endsWith('_count')) return 'trials';
    if (metricId == 'session.response_consistency_index') return 'index_0_100';
    return 'score';
  }
}
