import 'dart:collection';

import '../assessments/shared/assessment_models.dart';
import 'analysis_result_model.dart';

/// Computes strict comparability-gated longitudinal comparisons per activity for one profile.
abstract final class LongitudinalAnalyzer {
  static const List<String> _commonComparedMetrics = [
    'session.scheduled_accuracy_pct',
    'session.attempted_accuracy_pct',
    'session.completion_rate_pct',
    'session.median_rt_ms',
    'session.mean_rt_ms',
    'session.response_consistency_index',
  ];

  static Map<String, List<LongitudinalComparison>> analyzeProfile({
    required String profileId,
    required List<SessionAnalytics> sessionAnalyses,
  }) {
    final byActivity = SplayTreeMap<String, List<SessionAnalytics>>();
    for (final s in sessionAnalyses) {
      byActivity.putIfAbsent(s.activityCode, () => []).add(s);
    }

    final result = SplayTreeMap<String, List<LongitudinalComparison>>();
    for (final entry in byActivity.entries) {
      final code = entry.key;
      final ordered = entry.value;
      final comparisons = _analyzeActivity(
        profileId: profileId,
        activityCode: code,
        orderedSessions: ordered,
      );
      if (comparisons.isNotEmpty) {
        result[code] = comparisons;
      }
    }
    return result;
  }

  static List<LongitudinalComparison> _analyzeActivity({
    required String profileId,
    required String activityCode,
    required List<SessionAnalytics> orderedSessions,
  }) {
    final sortedAll = List<SessionAnalytics>.from(orderedSessions)..sort((a, b) {
      final s = a.startedAtEpochMs.compareTo(b.startedAtEpochMs);
      if (s != 0) return s;
      final c = (a.completedAtEpochMs ?? -1).compareTo(
        b.completedAtEpochMs ?? -1,
      );
      if (c != 0) return c;
      return a.sessionId.compareTo(b.sessionId);
    });

    final completedPool =
        sortedAll
            .where((s) => s.dataQuality.sessionStatus == 'completed')
            .toList();
    if (completedPool.isEmpty) return const [];

    final validCohortPool =
        completedPool
            .where(
              (s) =>
                  !s.dataQuality.hasBlockingErrors &&
                  s.configSignature.configSignatureValid &&
                  s.configSignature.cohortKey != null,
            )
            .toList();
    if (validCohortPool.isEmpty) return const [];

    final target = validCohortPool.last;
    final targetCohortKey = target.configSignature.cohortKey!;
    final targetIndexInCompleted = completedPool.indexWhere(
      (s) => s.sessionId == target.sessionId,
    );
    final targetIndexInAll = sortedAll.indexWhere(
      (s) => s.sessionId == target.sessionId,
    );

    int incompleteBetween(String? earlierId) {
      final startIdx =
          earlierId == null
              ? 0
              : sortedAll.indexWhere((s) => s.sessionId == earlierId) + 1;
      if (startIdx < 0 || startIdx >= targetIndexInAll) return 0;
      var count = 0;
      for (var i = startIdx; i < targetIndexInAll; i++) {
        if (sortedAll[i].dataQuality.sessionStatus != 'completed') {
          count++;
        }
      }
      return count;
    }

    final out = <LongitudinalComparison>[];

    // 1. Immediate previous completed session (primary default comparison, Decision B).
    if (targetIndexInCompleted > 0) {
      final prevCompleted = completedPool[targetIndexInCompleted - 1];
      out.addAll(
        _comparePair(
          profileId: profileId,
          activityCode: activityCode,
          earlier: prevCompleted,
          later: target,
          role: ComparisonRole.previousSession,
          isAdjacentCompletedSession: true,
          skippedInterveningCompletedCount: 0,
          skippedIncompleteAttemptCount: incompleteBetween(
            prevCompleted.sessionId,
          ),
        ),
      );

      // If immediate completed session was incompatible/blocked, also emit explicit
      // secondary cohort-adjacent comparison (without hiding the primary incompatibility).
      final isPrevSameCohort =
          !prevCompleted.dataQuality.hasBlockingErrors &&
          prevCompleted.configSignature.configSignatureValid &&
          prevCompleted.configSignature.cohortKey == targetCohortKey;
      if (!isPrevSameCohort) {
        final cohortBeforeTarget =
            validCohortPool
                .where(
                  (s) =>
                      s.sessionId != target.sessionId &&
                      s.configSignature.cohortKey == targetCohortKey,
                )
                .toList();
        if (cohortBeforeTarget.isNotEmpty) {
          final adjCohort = cohortBeforeTarget.last;
          final adjCompletedIdx = completedPool.indexWhere(
            (s) => s.sessionId == adjCohort.sessionId,
          );
          final skipped = (targetIndexInCompleted - adjCompletedIdx) - 1;
          out.addAll(
            _comparePair(
              profileId: profileId,
              activityCode: activityCode,
              earlier: adjCohort,
              later: target,
              role: ComparisonRole.cohortAdjacent,
              isAdjacentCompletedSession: false,
              skippedInterveningCompletedCount: skipped > 0 ? skipped : 0,
              skippedIncompleteAttemptCount: incompleteBetween(
                adjCohort.sessionId,
              ),
            ),
          );
        }
      }
    }

    // 2. Earliest valid baseline inside the exact same cohort (Decision B).
    final cohortMembers =
        validCohortPool
            .where((s) => s.configSignature.cohortKey == targetCohortKey)
            .toList();
    if (cohortMembers.length >= 2) {
      final earliestBaseline = cohortMembers.first;
      final baseIdx = completedPool.indexWhere(
        (s) => s.sessionId == earliestBaseline.sessionId,
      );
      final skipped = (targetIndexInCompleted - baseIdx) - 1;
      out.addAll(
        _comparePair(
          profileId: profileId,
          activityCode: activityCode,
          earlier: earliestBaseline,
          later: target,
          role: ComparisonRole.earliestValidBaseline,
          isAdjacentCompletedSession: skipped == 0,
          skippedInterveningCompletedCount: skipped > 0 ? skipped : 0,
          skippedIncompleteAttemptCount: incompleteBetween(
            earliestBaseline.sessionId,
          ),
        ),
      );
    } else {
      // Single valid session in cohort: emit explicit unavailable baseline without inventing an ID.
      final metricIds = <String>[
        ..._commonComparedMetrics,
        ..._activityMetricsFor(activityCode),
      ];
      final incCount = incompleteBetween(null);
      for (final metricId in metricIds) {
        final mLate = target.metricById(metricId);
        out.add(
          LongitudinalComparison(
            profileId: profileId,
            activityCode: activityCode,
            activityVersion: target.activityVersion,
            comparisonRole: ComparisonRole.earliestValidBaseline,
            configSignatureVersion: AnalyticsConstants.configSignatureVersion,
            baselineConfigHash: null,
            comparisonConfigHash: target.configSignature.baseSignatureHash,
            baselineSessionId: null,
            comparisonSessionId: target.sessionId,
            baselineStartedAtEpochMs: null,
            comparisonStartedAtEpochMs: target.startedAtEpochMs,
            isAdjacentCompletedSession: false,
            skippedInterveningCompletedCount: targetIndexInCompleted,
            skippedIncompleteAttemptCount: incCount,
            metricId: metricId,
            unit: mLate?.unit ?? _defaultUnitFor(metricId),
            earlierValue: null,
            laterValue: mLate?.value,
            absoluteDelta: null,
            relativeDeltaPct: null,
            direction: ChangeDirection.notComparable,
            comparability: ComparabilityStatus.notComparable,
            priorSessionsWithRecordedTrialsCount:
                target.priorSessionsWithRecordedTrialsCount,
            priorCompletedSessionCount: target.priorCompletedSessionCount,
            warningCodes: const [],
            incomparabilityReasonCode:
                AnalyticsConstants.cmpNoPriorComparableSession,
            explanationKeys: const ['expSessionsNotComparable'],
          ),
        );
      }
    }

    return out;
  }

  static List<LongitudinalComparison> _comparePair({
    required String profileId,
    required String activityCode,
    required SessionAnalytics earlier,
    required SessionAnalytics later,
    required ComparisonRole role,
    required bool isAdjacentCompletedSession,
    required int skippedInterveningCompletedCount,
    int skippedIncompleteAttemptCount = 0,
  }) {
    final metricIds = <String>[
      ..._commonComparedMetrics,
      ..._activityMetricsFor(activityCode),
    ];

    String? pairBlockReason;
    if (earlier.profileId != later.profileId ||
        earlier.activityCode != later.activityCode) {
      pairBlockReason = AnalyticsConstants.cmpConfigSignatureMismatch;
    } else if (earlier.dataQuality.sessionStatus != 'completed' ||
        later.dataQuality.sessionStatus != 'completed') {
      pairBlockReason = AnalyticsConstants.cmpIncompleteSession;
    } else if (earlier.dataQuality.hasBlockingErrors ||
        later.dataQuality.hasBlockingErrors) {
      pairBlockReason = AnalyticsConstants.cmpBlockingDqError;
    } else if (!earlier.dataQuality.planVerified ||
        !later.dataQuality.planVerified) {
      pairBlockReason = AnalyticsConstants.cmpMissingSessionPlan;
    } else if (!earlier.configSignature.configSignatureValid ||
        !later.configSignature.configSignatureValid) {
      pairBlockReason = AnalyticsConstants.cmpInvalidConfigSignature;
    } else if (earlier.activityVersion != later.activityVersion) {
      pairBlockReason = AnalyticsConstants.cmpIncompatibleActivityVersion;
    } else if (earlier.configSignature.baseSignatureHash !=
        later.configSignature.baseSignatureHash) {
      pairBlockReason = AnalyticsConstants.cmpConfigSignatureMismatch;
    }

    final warnings = <String>[];
    if (pairBlockReason == null) {
      if (earlier.configSignature.counterbalanceVariant !=
          later.configSignature.counterbalanceVariant) {
        warnings.add(AnalyticsConstants.cmpWarnCounterbalancedTemplateShift);
      }
      if (earlier.assistedByCaregiver != later.assistedByCaregiver) {
        warnings.add(AnalyticsConstants.cmpWarnAssistanceChanged);
      } else if (earlier.assistedByCaregiver || later.assistedByCaregiver) {
        warnings.add(AnalyticsConstants.cmpWarnCaregiverAssisted);
      }
      if (earlier.localeUsed != later.localeUsed) {
        warnings.add(AnalyticsConstants.cmpWarnLocaleChanged);
      }
      if (later.priorSessionsWithRecordedTrialsCount >= 1) {
        warnings.add(AnalyticsConstants.cmpWarnRepeatedExposure);
      }
      if (activityCode == ActivityCodes.executiveStepSequencing) {
        warnings.add(AnalyticsConstants.cmpWarnE2SpatialLayoutVaried);
      }
      if (role == ComparisonRole.cohortAdjacent) {
        warnings.add(AnalyticsConstants.cmpWarnNonAdjacentCohortMatch);
      }
    }

    final comparisons = <LongitudinalComparison>[];
    for (final metricId in metricIds) {
      final mEarly = earlier.metricById(metricId);
      final mLate = later.metricById(metricId);
      final unit = mLate?.unit ?? mEarly?.unit ?? _defaultUnitFor(metricId);

      if (pairBlockReason != null) {
        comparisons.add(
          LongitudinalComparison(
            profileId: profileId,
            activityCode: activityCode,
            activityVersion: later.activityVersion,
            comparisonRole: role,
            configSignatureVersion: AnalyticsConstants.configSignatureVersion,
            baselineConfigHash: earlier.configSignature.baseSignatureHash,
            comparisonConfigHash: later.configSignature.baseSignatureHash,
            baselineSessionId: earlier.sessionId,
            comparisonSessionId: later.sessionId,
            baselineStartedAtEpochMs: earlier.startedAtEpochMs,
            comparisonStartedAtEpochMs: later.startedAtEpochMs,
            isAdjacentCompletedSession: isAdjacentCompletedSession,
            skippedInterveningCompletedCount: skippedInterveningCompletedCount,
            skippedIncompleteAttemptCount: skippedIncompleteAttemptCount,
            metricId: metricId,
            unit: unit,
            earlierValue: null,
            laterValue: null,
            absoluteDelta: null,
            relativeDeltaPct: null,
            direction: ChangeDirection.notComparable,
            comparability: ComparabilityStatus.notComparable,
            priorSessionsWithRecordedTrialsCount:
                later.priorSessionsWithRecordedTrialsCount,
            priorCompletedSessionCount: later.priorCompletedSessionCount,
            warningCodes: warnings,
            incomparabilityReasonCode: pairBlockReason,
            explanationKeys: const ['expSessionsNotComparable'],
          ),
        );
        continue;
      }

      if (mEarly == null ||
          mLate == null ||
          !mEarly.isAvailable ||
          !mLate.isAvailable ||
          !mEarly.value!.isFinite ||
          !mLate.value!.isFinite) {
        comparisons.add(
          LongitudinalComparison(
            profileId: profileId,
            activityCode: activityCode,
            activityVersion: later.activityVersion,
            comparisonRole: role,
            configSignatureVersion: AnalyticsConstants.configSignatureVersion,
            baselineConfigHash: earlier.configSignature.baseSignatureHash,
            comparisonConfigHash: later.configSignature.baseSignatureHash,
            baselineSessionId: earlier.sessionId,
            comparisonSessionId: later.sessionId,
            baselineStartedAtEpochMs: earlier.startedAtEpochMs,
            comparisonStartedAtEpochMs: later.startedAtEpochMs,
            isAdjacentCompletedSession: isAdjacentCompletedSession,
            skippedInterveningCompletedCount: skippedInterveningCompletedCount,
            skippedIncompleteAttemptCount: skippedIncompleteAttemptCount,
            metricId: metricId,
            unit: unit,
            earlierValue: mEarly?.value,
            laterValue: mLate?.value,
            absoluteDelta: null,
            relativeDeltaPct: null,
            direction: ChangeDirection.insufficientData,
            comparability: ComparabilityStatus.insufficientData,
            priorSessionsWithRecordedTrialsCount:
                later.priorSessionsWithRecordedTrialsCount,
            priorCompletedSessionCount: later.priorCompletedSessionCount,
            warningCodes: warnings,
            incomparabilityReasonCode:
                AnalyticsConstants.cmpInsufficientObservations,
            explanationKeys: const ['expInsufficientDataForMetric'],
          ),
        );
        continue;
      }

      final v1 = mEarly.value!;
      final v2 = mLate.value!;
      final rawDelta = v2 - v1;
      final delta = rawDelta.isFinite ? (rawDelta == 0.0 ? 0.0 : rawDelta) : 0.0;
      final isRatioLatency = unit == 'ms';
      final epsilon =
          isRatioLatency
              ? AnalyticsConstants.rtQuantizationEpsilonMs
              : AnalyticsConstants.pctQuantizationEpsilon;

      final ChangeDirection direction;
      if (delta.abs() < epsilon) {
        direction = ChangeDirection.noMeaningfulDifference;
      } else if (delta > 0) {
        direction = ChangeDirection.increased;
      } else {
        direction = ChangeDirection.decreased;
      }

      double? relPct;
      final metricWarnings = List<String>.from(warnings);
      if (mEarly.eligibility.status == EligibilityStatus.eligibleWithWarnings ||
          mLate.eligibility.status == EligibilityStatus.eligibleWithWarnings) {
        metricWarnings.addAll(mEarly.eligibility.warningCodes);
        metricWarnings.addAll(mLate.eligibility.warningCodes);
      }

      if (isRatioLatency) {
        if (v1 > 0.0) {
          final rawRel = (delta / v1) * 100.0;
          if (rawRel.isFinite) {
            relPct = rawRel == 0.0 ? 0.0 : rawRel;
          }
        } else {
          metricWarnings.add(
            AnalyticsConstants.cmpZeroBaselineRelativeSuppressed,
          );
        }
      }

      comparisons.add(
        LongitudinalComparison(
          profileId: profileId,
          activityCode: activityCode,
          activityVersion: later.activityVersion,
          comparisonRole: role,
          configSignatureVersion: AnalyticsConstants.configSignatureVersion,
          baselineConfigHash: earlier.configSignature.baseSignatureHash,
          comparisonConfigHash: later.configSignature.baseSignatureHash,
          baselineSessionId: earlier.sessionId,
          comparisonSessionId: later.sessionId,
          baselineStartedAtEpochMs: earlier.startedAtEpochMs,
          comparisonStartedAtEpochMs: later.startedAtEpochMs,
          isAdjacentCompletedSession: isAdjacentCompletedSession,
          skippedInterveningCompletedCount: skippedInterveningCompletedCount,
          skippedIncompleteAttemptCount: skippedIncompleteAttemptCount,
          metricId: metricId,
          unit: unit,
          earlierValue: v1,
          laterValue: v2,
          absoluteDelta: delta,
          relativeDeltaPct: relPct,
          direction: direction,
          comparability:
              metricWarnings.isEmpty
                  ? ComparabilityStatus.comparable
                  : ComparabilityStatus.comparableWithWarnings,
          priorSessionsWithRecordedTrialsCount:
              later.priorSessionsWithRecordedTrialsCount,
          priorCompletedSessionCount: later.priorCompletedSessionCount,
          warningCodes: metricWarnings,
          explanationKeys: [
            if (direction == ChangeDirection.noMeaningfulDifference)
              'expLongitudinalNoDiff'
            else if (isRatioLatency)
              'expLongitudinalDiffRt'
            else
              'expLongitudinalDiffPct',
          ],
        ),
      );
    }

    return comparisons;
  }

  static List<String> _activityMetricsFor(String activityCode) {
    return switch (activityCode) {
      ActivityCodes.memoryObjectRecall => const [
        'mem_recall.mean_partial_recall_pct',
      ],
      ActivityCodes.attentionTargetScan => const [
        'att_scan.mean_partial_hit_pct',
      ],
      ActivityCodes.executiveCueSwitch => const [
        'exec_switch.repeat_accuracy_pct',
        'exec_switch.switch_accuracy_pct',
        'exec_switch.switch_cost_rt_ms',
      ],
      ActivityCodes.executiveStepSequencing => const [
        'exec_seq.positional_match_pct',
        'exec_seq.first_response_latency_ms',
      ],
      ActivityCodes.visuospatialPatternMatrix => const [
        'vis_matrix.partial_pattern_pct',
        'vis_matrix.jaccard_overlap_pct',
      ],
      ActivityCodes.visuospatialMentalRotation => const [
        'vis_rot.mirror_error_count',
        'vis_rot.disparity_delta_ms',
      ],
      _ => const [],
    };
  }

  static String _defaultUnitFor(String metricId) {
    if (metricId.endsWith('_ms')) return 'ms';
    if (metricId.endsWith('_pct')) return '%';
    if (metricId.endsWith('_count')) return 'trials';
    return 'score';
  }
}
