import 'dart:collection';

import '../../core/database/app_database.dart';
import '../assessments/shared/assessment_models.dart';
import 'analysis_result_model.dart';
import 'data_quality_validator.dart';
import 'feature_extractor.dart';
import 'metric_eligibility_evaluator.dart';

/// Exposure counts computed strictly from persisted prior session and response rows.
///
/// Note on completed zero-response semantics:
/// - [priorCompletedSessionCount] counts prior sessions with `status == 'completed' && !hasBlockingErrors`
///   (including valid-plan completed sessions with 0 recorded responses as completed-lifecycle records).
/// - [priorSessionsWithRecordedTrialsCount] strictly tracks response-backed sessions (`>= 1` matched response)
///   so a zero-response completed session yields `ExposureEvidenceStatus.unverifiedPriorAttemptOnly`
///   and never triggers repeated-exposure caveats on its own.
class PriorSessionBookkeeping {
  const PriorSessionBookkeeping({
    required this.priorSessionRecordCount,
    required this.priorSessionsWithRecordedTrialsCount,
    required this.priorAssistedWithRecordedTrialsCount,
    required this.priorCompletedSessionCount,
  });

  final int priorSessionRecordCount;
  final int priorSessionsWithRecordedTrialsCount;
  final int priorAssistedWithRecordedTrialsCount;
  final int priorCompletedSessionCount;
}

/// Computes validated SessionAnalytics and ActivityAnalytics without mutating stored rows.
abstract final class PerformanceAggregator {
  static SessionAnalytics aggregateSession({
    required ValidatedSessionBundle validated,
    required PriorSessionBookkeeping prior,
  }) {
    final s = validated.telemetry.session;
    final report = validated.report;
    final features = validated.verifiedFeatures;
    final n = report.scheduledTrialCount;
    final attemptedCount = features.correctCount + features.incorrectCount;
    final validRtCount = features.validTimedResponseCount;

    final ExposureEvidenceStatus exposureStatus;
    if (prior.priorSessionsWithRecordedTrialsCount >= 1) {
      exposureStatus = ExposureEvidenceStatus.verifiedTrialInteraction;
    } else if (prior.priorSessionRecordCount >= 1) {
      exposureStatus = ExposureEvidenceStatus.unverifiedPriorAttemptOnly;
    } else {
      exposureStatus = ExposureEvidenceStatus.none;
    }

    final SessionCompletenessStatus completenessStatus;
    if (s.status != 'completed' || report.hasBlockingErrors) {
      completenessStatus = SessionCompletenessStatus.incompleteOrInvalid;
    } else if (validRtCount == 0 && attemptedCount == 0) {
      completenessStatus =
          SessionCompletenessStatus.completedZeroValidResponses;
    } else if (features.missedCount > 0) {
      completenessStatus = SessionCompletenessStatus.completedWithTimeouts;
    } else {
      completenessStatus = SessionCompletenessStatus.completedAllResponded;
    }

    final commonMetrics = _buildCommonMetrics(
      report: report,
      features: features,
      n: n,
      attemptedCount: attemptedCount,
      validRtCount: validRtCount,
      validatedDurationMs: validated.validatedDurationMs,
    );

    final activityAnalytics =
        report.hasBlockingErrors
            ? null
            : _buildActivityAnalytics(
              validated: validated,
              n: n,
            );

    return SessionAnalytics(
      sessionId: s.id,
      profileId: s.profileId,
      domainId: ActivityCodes.domainFor(s.activityCode),
      activityCode: s.activityCode,
      activityVersion: s.activityVersion,
      startedAtEpochMs: s.startedAt,
      completedAtEpochMs: s.completedAt,
      localeUsed: s.localeUsed,
      assistedByCaregiver: s.assistedByCaregiver,
      legacySummaryBand: validated.telemetry.storedAnalysis?.summaryBand,
      completenessStatus: completenessStatus,
      exposureStatus: exposureStatus,
      priorSessionRecordCount: prior.priorSessionRecordCount,
      priorSessionsWithRecordedTrialsCount:
          prior.priorSessionsWithRecordedTrialsCount,
      priorAssistedWithRecordedTrialsCount:
          prior.priorAssistedWithRecordedTrialsCount,
      priorCompletedSessionCount: prior.priorCompletedSessionCount,
      scheduledTrialCount: n,
      attemptedTrialCount: attemptedCount,
      correctCount: features.correctCount,
      incorrectCount: features.incorrectCount,
      explicitMissedCount: report.explicitMissedCount,
      implicitMissingTrialCount: report.implicitMissingTrialCount,
      validTimedResponseCount: validRtCount,
      validatedDurationMs: validated.validatedDurationMs,
      configSignature: validated.configSignature,
      commonMetrics: commonMetrics,
      activityAnalytics: activityAnalytics,
      dataQuality: report,
      explanations: const [], // Populated downstream by ExplanationEngine
    );
  }

  static Map<String, MetricObservation> _buildCommonMetrics({
    required DataQualityReport report,
    required ExtractedFeatures features,
    required int n,
    required int attemptedCount,
    required int validRtCount,
    required int? validatedDurationMs,
  }) {
    final obs = <String, MetricObservation>{};

    void put({
      required String id,
      required MetricCategory category,
      required double? value,
      required String unit,
      required String sourceField,
      required String formulaId,
      required int validCount,
      required int requiredMin,
      String? customReason,
      List<String> extraWarnings = const [],
    }) {
      final elig = MetricEligibilityEvaluator.build(
        metricId: id,
        report: report,
        validObservationCount: validCount,
        requiredMinimumObservations: requiredMin,
        customIneligibleReasonCode: customReason,
        extraWarnings: extraWarnings,
      );
      obs[id] = MetricObservation(
        metricId: id,
        category: category,
        value: value,
        unit: unit,
        isExploratory: false,
        eligibility: elig,
        sourceField: sourceField,
        formulaId: formulaId,
      );
    }

    put(
      id: 'session.scheduled_trial_count',
      category: MetricCategory.completion,
      value: n.toDouble(),
      unit: 'trials',
      sourceField: report.planVerified ? 'sessionPlanJson' : 'recordedResponses',
      formulaId: 'FORMULA_SCHEDULED_TRIAL_COUNT',
      validCount: n,
      requiredMin: 1,
    );

    put(
      id: 'session.attempted_trial_count',
      category: MetricCategory.completion,
      value: attemptedCount.toDouble(),
      unit: 'trials',
      sourceField: 'correctCount+incorrectCount',
      formulaId: 'FORMULA_ATTEMPTED_TRIAL_COUNT',
      validCount: n > 0 ? 1 : 0,
      requiredMin: 1,
    );

    put(
      id: 'session.missed_trial_count',
      category: MetricCategory.completion,
      value: features.missedCount.toDouble(),
      unit: 'trials',
      sourceField: 'missedCount',
      formulaId: 'FORMULA_MISSED_TRIAL_COUNT',
      validCount: n,
      requiredMin: 1,
    );

    put(
      id: 'session.completion_rate_pct',
      category: MetricCategory.completion,
      value: n > 0 ? (attemptedCount / n) * 100.0 : null,
      unit: '%',
      sourceField: 'attemptedTrialCount/N',
      formulaId: 'FORMULA_COMPLETION_RATE_PCT',
      validCount: n,
      requiredMin: 1,
    );

    put(
      id: 'session.scheduled_accuracy_pct',
      category: MetricCategory.accuracy,
      value: features.accuracyPct,
      unit: '%',
      sourceField: 'accuracyPct',
      formulaId: 'FORMULA_SCHEDULED_ACCURACY_PCT',
      validCount: n,
      requiredMin: 1,
    );

    put(
      id: 'session.attempted_accuracy_pct',
      category: MetricCategory.accuracy,
      value:
          attemptedCount > 0
              ? (features.correctCount / attemptedCount) * 100.0
              : null,
      unit: '%',
      sourceField: 'correctCount/(correctCount+incorrectCount)',
      formulaId: 'FORMULA_ATTEMPTED_ACCURACY_PCT',
      validCount: attemptedCount,
      requiredMin: 1,
    );

    put(
      id: 'session.valid_timed_response_count',
      category: MetricCategory.reactionTime,
      value: validRtCount.toDouble(),
      unit: 'responses',
      sourceField: 'validTimedResponseCount',
      formulaId: 'FORMULA_VALID_TIMED_COUNT',
      validCount: 1,
      requiredMin: 1,
    );

    final rtQualityWarnings = <String>[
      if (report.excludedInvalidRtCount > 0)
        AnalyticsConstants.dqInvalidNegativeRt,
      if (report.fastRtCount > 0) AnalyticsConstants.dqWarnFastOrZeroRt,
      if (report.outOfWindowRtCount > 0)
        AnalyticsConstants.dqWarnRtExceedsWindow,
    ];

    put(
      id: 'session.mean_rt_ms',
      category: MetricCategory.reactionTime,
      value: validRtCount >= 1 ? features.meanRtMs : null,
      unit: 'ms',
      sourceField: 'meanRtMs',
      formulaId: 'FORMULA_MEAN_RT_MS',
      validCount: validRtCount,
      requiredMin: 1,
      extraWarnings: rtQualityWarnings,
    );

    put(
      id: 'session.median_rt_ms',
      category: MetricCategory.reactionTime,
      value: validRtCount >= 1 ? features.medianRtMs : null,
      unit: 'ms',
      sourceField: 'medianRtMs',
      formulaId: 'FORMULA_MEDIAN_RT_MS',
      validCount: validRtCount,
      requiredMin: 1,
      extraWarnings: rtQualityWarnings,
    );

    put(
      id: 'session.rt_std_ms',
      category: MetricCategory.reactionTime,
      value: validRtCount >= 2 ? features.rtStdMs : null,
      unit: 'ms',
      sourceField: 'rtStdMs',
      formulaId: 'FORMULA_POPULATION_RT_STD_MS',
      validCount: validRtCount,
      requiredMin: 2,
      extraWarnings: rtQualityWarnings,
    );

    // Consistency strictly requires verified plan, validCount >= 2, and meanRt > 0.
    String? consistencyCustomReason;
    if (!report.planVerified) {
      consistencyCustomReason = AnalyticsConstants.eligMissingPlanRequired;
    } else if (validRtCount >= 2 && features.meanRtMs <= 0.0) {
      consistencyCustomReason = AnalyticsConstants.eligUndefinedZeroMeanRt;
    }
    put(
      id: 'session.response_consistency_index',
      category: MetricCategory.consistency,
      value:
          (report.planVerified && validRtCount >= 2 && features.meanRtMs > 0.0)
              ? features.responseConsistencyIndex
              : null,
      unit: 'score',
      sourceField: 'responseConsistencyIndex',
      formulaId: 'FORMULA_RESPONSE_CONSISTENCY_INDEX',
      validCount: validRtCount,
      requiredMin: 2,
      customReason: consistencyCustomReason,
      extraWarnings: rtQualityWarnings,
    );

    String? durationReason;
    if (report.sessionStatus != 'completed') {
      durationReason = AnalyticsConstants.eligSessionNotCompleted;
    } else if (report.hasCode(AnalyticsConstants.dqMissingTotalDuration)) {
      durationReason = AnalyticsConstants.eligMissingDuration;
    } else if (report.hasCode(AnalyticsConstants.dqNegativeDuration)) {
      durationReason = AnalyticsConstants.eligNegativeDuration;
    } else if (report.hasCode(AnalyticsConstants.dqDurationMismatch)) {
      durationReason = AnalyticsConstants.eligDurationMismatch;
    }
    put(
      id: 'session.active_duration_ms',
      category: MetricCategory.completion,
      value: durationReason == null ? validatedDurationMs?.toDouble() : null,
      unit: 'ms',
      sourceField: 'totalDurationMs',
      formulaId: 'FORMULA_VALIDATED_ACTIVE_DURATION_MS',
      validCount: durationReason == null ? 1 : 0,
      requiredMin: 1,
      customReason: durationReason,
    );

    return obs;
  }

  static ActivityAnalytics _buildActivityAnalytics({
    required ValidatedSessionBundle validated,
    required int n,
  }) {
    final s = validated.telemetry.session;
    final report = validated.report;
    final responses = validated.matchedResponses;
    final payloads = validated.decodedPayloadsByTrialKey;
    final malformed = validated.malformedPayloadTrialKeys;
    final plan = validated.plan;

    final timeoutReasonCounts = SplayTreeMap<String, int>();
    for (final r in responses) {
      final p = payloads[r.trialKey];
      final reason = p?['timeoutReason'];
      if (reason is String && reason.isNotEmpty) {
        timeoutReasonCounts[reason] = (timeoutReasonCounts[reason] ?? 0) + 1;
      }
    }

    final validPayloadCount = payloads.length;
    final anyMalformedCount = malformed.length;
    final rtQualityWarnings = <String>[
      if (report.excludedInvalidRtCount > 0)
        AnalyticsConstants.dqInvalidNegativeRt,
      if (report.fastRtCount > 0) AnalyticsConstants.dqWarnFastOrZeroRt,
      if (report.outOfWindowRtCount > 0)
        AnalyticsConstants.dqWarnRtExceedsWindow,
    ];

    final metrics = <String, MetricObservation>{};
    final tierBreakdown = _buildTierBreakdown(
      plan: plan,
      responses: responses,
      payloads: payloads,
    );

    MetricObservation makeObs({
      required String id,
      required double? value,
      required String unit,
      required bool isExploratory,
      required String sourceField,
      required String formulaId,
      required int validCount,
      required int requiredMin,
      bool requiresPlan = false,
      bool blockedByMalformed = false,
      String? customReason,
      List<String> extraWarnings = const [],
      Map<String, Object?> traceParameters = const {},
    }) {
      final elig = MetricEligibilityEvaluator.build(
        metricId: id,
        report: report,
        validObservationCount: validCount,
        requiredMinimumObservations: requiredMin,
        requiresVerifiedPlan: requiresPlan,
        blockedByMalformedPayload: blockedByMalformed,
        customIneligibleReasonCode: customReason,
        extraWarnings: extraWarnings,
      );
      return MetricObservation(
        metricId: id,
        category: MetricCategory.activitySpecific,
        value: value,
        unit: unit,
        isExploratory: isExploratory,
        prototypeValidationStatus:
            isExploratory ? AnalyticsConstants.prototypeValidationStatus : null,
        eligibility: elig,
        sourceField: sourceField,
        formulaId: formulaId,
        traceParameters: traceParameters,
      );
    }

    void addScheduledTierMetrics(String prefix) {
      if (!report.planVerified || plan == null) {
        for (var tier = 1; tier <= 3; tier++) {
          final id = '$prefix.tier_${tier}_accuracy_pct';
          metrics[id] = makeObs(
            id: id,
            value: null,
            unit: '%',
            isExploratory: false,
            sourceField: 'tierBreakdown.tier_$tier',
            formulaId: 'FORMULA_SCHEDULED_TIER_ACCURACY_PCT',
            validCount: 0,
            requiredMin: 1,
            requiresPlan: true,
          );
        }
        return;
      }

      final respByKey = {for (final r in responses) r.trialKey: r};
      for (var tier = 1; tier <= 3; tier++) {
        final scheduledTier = plan.trials.where((t) => t.tier == tier).toList();
        if (scheduledTier.isEmpty) continue;
        var correct = 0;
        for (final t in scheduledTier) {
          final r = respByKey[t.trialKey];
          if (r != null && !r.isMissed && r.isCorrect) correct++;
        }
        final id = '$prefix.tier_${tier}_accuracy_pct';
        metrics[id] = makeObs(
          id: id,
          value: (correct / scheduledTier.length) * 100.0,
          unit: '%',
          isExploratory: false,
          sourceField: 'tierBreakdown.tier_$tier',
          formulaId: 'FORMULA_SCHEDULED_TIER_ACCURACY_PCT',
          validCount: scheduledTier.length,
          requiredMin: 1,
          requiresPlan: true,
        );
      }
    }

    switch (s.activityCode) {
      case ActivityCodes.memoryObjectRecall:
        addScheduledTierMetrics('mem_recall');
        final sumRatio = _sumPayloadRatios(
          responses,
          payloads,
          'partialRecallRatio',
        );
        final noPayloads = validPayloadCount == 0;
        metrics['mem_recall.mean_partial_recall_pct'] = makeObs(
          id: 'mem_recall.mean_partial_recall_pct',
          value:
              (report.planVerified &&
                      !noPayloads &&
                      anyMalformedCount == 0 &&
                      n > 0)
                  ? (sumRatio / n) * 100.0
                  : null,
          unit: '%',
          isExploratory: false,
          sourceField: 'partialRecallRatio',
          formulaId: 'FORMULA_SCHEDULED_PARTIAL_RECALL_PCT',
          validCount: validPayloadCount,
          requiredMin: 1,
          requiresPlan: true,
          blockedByMalformed: anyMalformedCount > 0,
          customReason: noPayloads ? AnalyticsConstants.eligNoValidPayloads : null,
          extraWarnings: [
            if (report.implicitMissingTrialCount > 0)
              AnalyticsConstants.eligWarnImplicitMissesAsZero,
          ],
          traceParameters: {
            'scheduledDenominator': n,
            'recordedPayloadCount': validPayloadCount,
          },
        );
        final hits = _sumPayloadInt(payloads, 'hits');
        final omissions = _sumPayloadInt(payloads, 'omissions');
        final fp = _sumPayloadInt(payloads, 'falsePositives');
        for (final entry in {
          'mem_recall.total_hits': hits,
          'mem_recall.total_omissions': omissions,
          'mem_recall.total_false_positives': fp,
        }.entries) {
          metrics[entry.key] = makeObs(
            id: entry.key,
            value:
                (!noPayloads && anyMalformedCount == 0)
                    ? entry.value.toDouble()
                    : null,
            unit: 'items',
            isExploratory: false,
            sourceField: entry.key.split('.').last,
            formulaId: 'FORMULA_RECORDED_ITEM_COUNT',
            validCount: validPayloadCount,
            requiredMin: 1,
            blockedByMalformed: anyMalformedCount > 0,
            customReason:
                noPayloads ? AnalyticsConstants.eligNoValidPayloads : null,
            extraWarnings: [
              if (report.implicitMissingTrialCount > 0)
                AnalyticsConstants.eligWarnRecordedSubsetOnly,
            ],
            traceParameters: {
              'recordedPayloadCount': validPayloadCount,
              'missingPayloadCount':
                  report.planVerified ? n - validPayloadCount : 0,
            },
          );
        }

      case ActivityCodes.memoryPairMatch:
        addScheduledTierMetrics('mem_pair');

      case ActivityCodes.attentionTargetScan:
        addScheduledTierMetrics('att_scan');
        final noPayloads = validPayloadCount == 0;
        final sumRatio = _sumPayloadRatios(
          responses,
          payloads,
          'partialHitRatio',
        );
        metrics['att_scan.mean_partial_hit_pct'] = makeObs(
          id: 'att_scan.mean_partial_hit_pct',
          value:
              (report.planVerified &&
                      !noPayloads &&
                      anyMalformedCount == 0 &&
                      n > 0)
                  ? (sumRatio / n) * 100.0
                  : null,
          unit: '%',
          isExploratory: false,
          sourceField: 'partialHitRatio',
          formulaId: 'FORMULA_SCHEDULED_PARTIAL_HIT_PCT',
          validCount: validPayloadCount,
          requiredMin: 1,
          requiresPlan: true,
          blockedByMalformed: anyMalformedCount > 0,
          customReason: noPayloads ? AnalyticsConstants.eligNoValidPayloads : null,
          extraWarnings: [
            if (report.implicitMissingTrialCount > 0)
              AnalyticsConstants.eligWarnImplicitMissesAsZero,
          ],
          traceParameters: {
            'scheduledDenominator': n,
            'recordedPayloadCount': validPayloadCount,
          },
        );
        final comm = _sumPayloadInt(payloads, 'commissionErrors');
        metrics['att_scan.commission_errors'] = makeObs(
          id: 'att_scan.commission_errors',
          value:
              (!noPayloads && anyMalformedCount == 0)
                  ? comm.toDouble()
                  : null,
          unit: 'taps',
          isExploratory: false,
          sourceField: 'commissionErrors',
          formulaId: 'FORMULA_RECORDED_COMMISSION_COUNT',
          validCount: validPayloadCount,
          requiredMin: 1,
          blockedByMalformed: anyMalformedCount > 0,
          customReason:
              noPayloads ? AnalyticsConstants.eligNoValidPayloads : null,
          extraWarnings: [
            if (report.implicitMissingTrialCount > 0)
              AnalyticsConstants.eligWarnRecordedSubsetOnly,
          ],
        );

      case ActivityCodes.attentionRuleDiscrimination:
        addScheduledTierMetrics('att_rule');

      case ActivityCodes.executiveCueSwitch:
        // E1 reconstructs transitionType strictly from verified SessionPlan + SQLite columns.
        if (!report.planVerified || plan == null) {
          for (final id in const [
            'exec_switch.repeat_accuracy_pct',
            'exec_switch.switch_accuracy_pct',
            'exec_switch.repeat_mean_rt_ms',
            'exec_switch.switch_mean_rt_ms',
            'exec_switch.switch_cost_rt_ms',
          ]) {
            metrics[id] = makeObs(
              id: id,
              value: null,
              unit: id.endsWith('pct') ? '%' : 'ms',
              isExploratory: true,
              sourceField: id.split('.').last,
              formulaId: 'FORMULA_E1_${id.split('.').last.toUpperCase()}',
              validCount: 0,
              requiredMin: 1,
              requiresPlan: true,
            );
          }
        } else {
          final respByKey = {for (final r in responses) r.trialKey: r};
          final repeatTrials =
              plan.trials
                  .where((t) => t.payload['transitionType'] == 'repeat')
                  .toList();
          final switchTrials =
              plan.trials
                  .where((t) => t.payload['transitionType'] == 'switch')
                  .toList();

          var repCorrect = 0;
          var swCorrect = 0;
          final repRts = <double>[];
          final swRts = <double>[];

          for (final t in repeatTrials) {
            final r = respByKey[t.trialKey];
            if (r != null && !r.isMissed && r.isCorrect) {
              repCorrect++;
              if (r.responseTimeMs >= 0) {
                repRts.add(r.responseTimeMs.toDouble());
              }
            }
          }
          for (final t in switchTrials) {
            final r = respByKey[t.trialKey];
            if (r != null && !r.isMissed && r.isCorrect) {
              swCorrect++;
              if (r.responseTimeMs >= 0) {
                swRts.add(r.responseTimeMs.toDouble());
              }
            }
          }

          metrics['exec_switch.repeat_accuracy_pct'] = makeObs(
            id: 'exec_switch.repeat_accuracy_pct',
            value:
                repeatTrials.isNotEmpty
                    ? (repCorrect / repeatTrials.length) * 100.0
                    : null,
            unit: '%',
            isExploratory: true,
            sourceField: 'repeatAccuracyPct',
            formulaId: 'FORMULA_E1_REPEAT_ACC_PCT',
            validCount: repeatTrials.length,
            requiredMin: 1,
            requiresPlan: true,
            traceParameters: {
              'scheduledRepeatTrials': repeatTrials.length,
              'baselineExcluded': true,
            },
          );
          metrics['exec_switch.switch_accuracy_pct'] = makeObs(
            id: 'exec_switch.switch_accuracy_pct',
            value:
                switchTrials.isNotEmpty
                    ? (swCorrect / switchTrials.length) * 100.0
                    : null,
            unit: '%',
            isExploratory: true,
            sourceField: 'switchAccuracyPct',
            formulaId: 'FORMULA_E1_SWITCH_ACC_PCT',
            validCount: switchTrials.length,
            requiredMin: 1,
            requiresPlan: true,
            traceParameters: {
              'scheduledSwitchTrials': switchTrials.length,
              'baselineExcluded': true,
            },
          );

          final repMean =
              repRts.isNotEmpty
                  ? repRts.reduce((a, b) => a + b) / repRts.length
                  : null;
          final swMean =
              swRts.isNotEmpty
                  ? swRts.reduce((a, b) => a + b) / swRts.length
                  : null;

          metrics['exec_switch.repeat_mean_rt_ms'] = makeObs(
            id: 'exec_switch.repeat_mean_rt_ms',
            value: repMean,
            unit: 'ms',
            isExploratory: true,
            sourceField: 'repeatMeanRtMs',
            formulaId: 'FORMULA_E1_REPEAT_MEAN_RT_MS',
            validCount: repRts.length,
            requiredMin: 1,
            requiresPlan: true,
            extraWarnings: rtQualityWarnings,
          );
          metrics['exec_switch.switch_mean_rt_ms'] = makeObs(
            id: 'exec_switch.switch_mean_rt_ms',
            value: swMean,
            unit: 'ms',
            isExploratory: true,
            sourceField: 'switchMeanRtMs',
            formulaId: 'FORMULA_E1_SWITCH_MEAN_RT_MS',
            validCount: swRts.length,
            requiredMin: 1,
            requiresPlan: true,
            extraWarnings: rtQualityWarnings,
          );

          final bothGe2 = repRts.length >= 2 && swRts.length >= 2;
          metrics['exec_switch.switch_cost_rt_ms'] = makeObs(
            id: 'exec_switch.switch_cost_rt_ms',
            value: bothGe2 ? (swMean! - repMean!) : null,
            unit: 'ms',
            isExploratory: true,
            sourceField: 'exploratorySwitchCostRtMs',
            formulaId: 'FORMULA_E1_EXPLORATORY_SWITCH_COST_MS',
            validCount: repRts.length + swRts.length,
            requiredMin: 4,
            requiresPlan: true,
            customReason:
                bothGe2 ? null : AnalyticsConstants.eligInsufficientContrastRts,
            extraWarnings: rtQualityWarnings,
            traceParameters: {
              'repeatValidCorrectRtCount': repRts.length,
              'switchValidCorrectRtCount': swRts.length,
              'baselineExcluded': true,
            },
          );
        }

      case ActivityCodes.executiveStepSequencing:
        final noPayloads = validPayloadCount == 0;
        final sumRatio = _sumPayloadRatios(
          responses,
          payloads,
          'positionalMatchRatio',
        );
        metrics['exec_seq.positional_match_pct'] = makeObs(
          id: 'exec_seq.positional_match_pct',
          value:
              (report.planVerified &&
                      !noPayloads &&
                      anyMalformedCount == 0 &&
                      n > 0)
                  ? (sumRatio / n) * 100.0
                  : null,
          unit: '%',
          isExploratory: true,
          sourceField: 'meanPositionalMatchPct',
          formulaId: 'FORMULA_E2_POSITIONAL_MATCH_PCT',
          validCount: validPayloadCount,
          requiredMin: 1,
          requiresPlan: true,
          blockedByMalformed: anyMalformedCount > 0,
          customReason:
              noPayloads ? AnalyticsConstants.eligNoValidPayloads : null,
          extraWarnings: [
            if (report.implicitMissingTrialCount > 0)
              AnalyticsConstants.eligWarnImplicitMissesAsZero,
          ],
          traceParameters: {
            'scheduledDenominator': n,
            'recordedPayloadCount': validPayloadCount,
          },
        );

        final latencies = <double>[];
        for (final r in responses) {
          final lat = payloads[r.trialKey]?['firstResponseLatencyMs'];
          if (lat is num && lat.isFinite && lat >= 0) {
            latencies.add(lat.toDouble());
          }
        }
        metrics['exec_seq.first_response_latency_ms'] = makeObs(
          id: 'exec_seq.first_response_latency_ms',
          value:
              (anyMalformedCount == 0 && latencies.isNotEmpty)
                  ? latencies.reduce((a, b) => a + b) / latencies.length
                  : null,
          unit: 'ms',
          isExploratory: true,
          sourceField: 'meanFirstResponseLatencyMs',
          formulaId: 'FORMULA_E2_FIRST_RESPONSE_LATENCY_MS',
          validCount: latencies.length,
          requiredMin: 1,
          blockedByMalformed: anyMalformedCount > 0,
          customReason:
              (anyMalformedCount == 0 && latencies.isEmpty)
                  ? AnalyticsConstants.eligNoValidRt
                  : null,
        );

        final intrusions = _sumPayloadInt(payloads, 'distractorIntrusionCount');
        metrics['exec_seq.distractor_intrusions'] = makeObs(
          id: 'exec_seq.distractor_intrusions',
          value:
              (report.planVerified && !noPayloads && anyMalformedCount == 0)
                  ? intrusions.toDouble()
                  : null,
          unit: 'taps',
          isExploratory: true,
          sourceField: 'totalDistractorIntrusions',
          formulaId: 'FORMULA_E2_DISTRACTOR_INTRUSIONS',
          validCount: validPayloadCount,
          requiredMin: 1,
          requiresPlan: true,
          blockedByMalformed: anyMalformedCount > 0,
          customReason:
              noPayloads ? AnalyticsConstants.eligNoValidPayloads : null,
          extraWarnings: [
            if (report.implicitMissingTrialCount > 0)
              AnalyticsConstants.eligWarnRecordedSubsetOnly,
          ],
        );

      case ActivityCodes.visuospatialPatternMatrix:
        final noPayloads = validPayloadCount == 0;
        final partialSum = _sumPayloadRatios(
          responses,
          payloads,
          'partialPatternRatio',
        );
        final jaccardSum = _sumPayloadRatios(
          responses,
          payloads,
          'jaccardOverlap',
        );
        final blockedMalformed = anyMalformedCount > 0;
        metrics['vis_matrix.partial_pattern_pct'] = makeObs(
          id: 'vis_matrix.partial_pattern_pct',
          value:
              (report.planVerified && !noPayloads && !blockedMalformed && n > 0)
                  ? (partialSum / n) * 100.0
                  : null,
          unit: '%',
          isExploratory: true,
          sourceField: 'meanPartialPatternPct',
          formulaId: 'FORMULA_V1_PARTIAL_PATTERN_PCT',
          validCount: validPayloadCount,
          requiredMin: 1,
          requiresPlan: true,
          blockedByMalformed: blockedMalformed,
          customReason:
              noPayloads ? AnalyticsConstants.eligNoValidPayloads : null,
          extraWarnings: [
            if (report.implicitMissingTrialCount > 0)
              AnalyticsConstants.eligWarnImplicitMissesAsZero,
          ],
          traceParameters: {
            'scheduledDenominator': n,
            'recordedPayloadCount': validPayloadCount,
          },
        );
        metrics['vis_matrix.jaccard_overlap_pct'] = makeObs(
          id: 'vis_matrix.jaccard_overlap_pct',
          value:
              (report.planVerified && !noPayloads && !blockedMalformed && n > 0)
                  ? (jaccardSum / n) * 100.0
                  : null,
          unit: '%',
          isExploratory: true,
          sourceField: 'meanJaccardPct',
          formulaId: 'FORMULA_V1_JACCARD_OVERLAP_PCT',
          validCount: validPayloadCount,
          requiredMin: 1,
          requiresPlan: true,
          blockedByMalformed: blockedMalformed,
          customReason:
              noPayloads ? AnalyticsConstants.eligNoValidPayloads : null,
          extraWarnings: [
            if (report.implicitMissingTrialCount > 0)
              AnalyticsConstants.eligWarnImplicitMissesAsZero,
          ],
          traceParameters: {
            'scheduledDenominator': n,
            'recordedPayloadCount': validPayloadCount,
          },
        );

        for (final pair in [
          ('vis_matrix.total_hits', 'hits'),
          ('vis_matrix.total_omissions', 'omissions'),
          ('vis_matrix.total_false_alarms', 'falseAlarms'),
        ]) {
          final countVal = _sumPayloadInt(payloads, pair.$2);
          metrics[pair.$1] = makeObs(
            id: pair.$1,
            value:
                (report.planVerified && !noPayloads && !blockedMalformed)
                    ? countVal.toDouble()
                    : null,
            unit: 'cells',
            isExploratory: true,
            sourceField: pair.$2,
            formulaId: 'FORMULA_V1_RECORDED_CELL_COUNT',
            validCount: validPayloadCount,
            requiredMin: 1,
            requiresPlan: true,
            blockedByMalformed: blockedMalformed,
            customReason:
                noPayloads ? AnalyticsConstants.eligNoValidPayloads : null,
            extraWarnings: [
              if (report.implicitMissingTrialCount > 0)
                AnalyticsConstants.eligWarnRecordedSubsetOnly,
            ],
            traceParameters: {
              'recordedPayloadCount': validPayloadCount,
              'missingPayloadCount':
                  report.planVerified ? n - validPayloadCount : 0,
            },
          );
        }

      case ActivityCodes.visuospatialMentalRotation:
        final noPayloads = validPayloadCount == 0;
        final attemptedNonMissed = responses.where((r) => !r.isMissed).toList();
        final nonMissedErrors =
            attemptedNonMissed.where((r) => !r.isCorrect).toList();
        final malformedOnError =
            nonMissedErrors.any((r) => malformed.contains(r.trialKey));

        var mirrorErrors = 0;
        var structuralErrors = 0;
        for (final r in nonMissedErrors) {
          final p = payloads[r.trialKey];
          if (p == null) continue;
          if (p['pickedMirrorError'] == true || p['selectedRole'] == 'mirror') {
            mirrorErrors++;
          } else if (p['selectedRole'] == 'structural') {
            structuralErrors++;
          }
        }

        final subsetWarn = [
          if (report.implicitMissingTrialCount > 0)
            AnalyticsConstants.eligWarnRecordedSubsetOnly,
        ];
        final errorMetricBlocked = noPayloads || malformedOnError;

        metrics['vis_rot.mirror_error_count'] = makeObs(
          id: 'vis_rot.mirror_error_count',
          value: errorMetricBlocked ? null : mirrorErrors.toDouble(),
          unit: 'trials',
          isExploratory: true,
          sourceField: 'mirrorErrorCount',
          formulaId: 'FORMULA_V2_MIRROR_ERROR_COUNT',
          validCount: validPayloadCount,
          requiredMin: 1,
          blockedByMalformed: malformedOnError,
          customReason:
              noPayloads ? AnalyticsConstants.eligNoValidPayloads : null,
          extraWarnings: subsetWarn,
        );
        metrics['vis_rot.structural_error_count'] = makeObs(
          id: 'vis_rot.structural_error_count',
          value: errorMetricBlocked ? null : structuralErrors.toDouble(),
          unit: 'trials',
          isExploratory: true,
          sourceField: 'structuralErrorCount',
          formulaId: 'FORMULA_V2_STRUCTURAL_ERROR_COUNT',
          validCount: validPayloadCount,
          requiredMin: 1,
          blockedByMalformed: malformedOnError,
          customReason:
              noPayloads ? AnalyticsConstants.eligNoValidPayloads : null,
          extraWarnings: subsetWarn,
        );
        metrics['vis_rot.mirror_error_share_of_errors_pct'] = makeObs(
          id: 'vis_rot.mirror_error_share_of_errors_pct',
          value:
              (!errorMetricBlocked && nonMissedErrors.isNotEmpty)
                  ? (mirrorErrors / nonMissedErrors.length) * 100.0
                  : null,
          unit: '%',
          isExploratory: true,
          sourceField: 'mirrorErrorCount/incorrectCount',
          formulaId: 'FORMULA_V2_ERROR_SHARE_PCT',
          validCount: nonMissedErrors.length,
          requiredMin: 1,
          blockedByMalformed: malformedOnError,
          extraWarnings: subsetWarn,
        );
        metrics['vis_rot.mirror_error_rate_attempted_pct'] = makeObs(
          id: 'vis_rot.mirror_error_rate_attempted_pct',
          value:
              (!errorMetricBlocked && attemptedNonMissed.isNotEmpty)
                  ? (mirrorErrors / attemptedNonMissed.length) * 100.0
                  : null,
          unit: '%',
          isExploratory: true,
          sourceField: 'mirrorErrorCount/attemptedTrialCount',
          formulaId: 'FORMULA_V2_ATTEMPTED_RATE_PCT',
          validCount: attemptedNonMissed.length,
          requiredMin: 1,
          blockedByMalformed: malformedOnError,
          extraWarnings: subsetWarn,
        );
        metrics['vis_rot.mirror_error_rate_scheduled_pct'] = makeObs(
          id: 'vis_rot.mirror_error_rate_scheduled_pct',
          value:
              (report.planVerified && !errorMetricBlocked && n > 0)
                  ? (mirrorErrors / n) * 100.0
                  : null,
          unit: '%',
          isExploratory: true,
          sourceField: 'mirrorErrorCount/scheduledTrialCount',
          formulaId: 'FORMULA_V2_SCHEDULED_RATE_PCT',
          validCount: n,
          requiredMin: 1,
          requiresPlan: true,
          blockedByMalformed: malformedOnError,
          extraWarnings: subsetWarn,
        );

        // V2 4-block angular disparity contrast: [90, 270] -> 90 deg bin vs [180] -> 180 deg bin;
        // Tier 3 (5-block) excluded.
        final rt90 = <double>[];
        final rt180 = <double>[];
        var malformedOn4BlockCorrect = false;
        for (final r in attemptedNonMissed) {
          if (!r.isCorrect || r.responseTimeMs < 0) continue;
          final planTrial = plan?.trials.cast<PlannedTrial?>().firstWhere(
            (t) => t?.trialKey == r.trialKey,
            orElse: () => null,
          );
          final p = payloads[r.trialKey];
          final blocks =
              planTrial?.payload['complexityBlocks'] ?? p?['complexityBlocks'];
          final disparity =
              planTrial?.payload['angularDisparityDeg'] ??
              p?['angularDisparityDeg'];
          if (blocks == null || disparity == null) {
            malformedOn4BlockCorrect = true;
            continue;
          }
          if (blocks == 4) {
            if (disparity == 90) {
              rt90.add(r.responseTimeMs.toDouble());
            } else if (disparity == 180) {
              rt180.add(r.responseTimeMs.toDouble());
            }
          }
        }
        final bothBinsOk = rt90.length >= 2 && rt180.length >= 2;
        final disparityVal =
            bothBinsOk
                ? (rt180.reduce((a, b) => a + b) / rt180.length) -
                    (rt90.reduce((a, b) => a + b) / rt90.length)
                : null;
        metrics['vis_rot.disparity_delta_ms'] = makeObs(
          id: 'vis_rot.disparity_delta_ms',
          value: (!malformedOn4BlockCorrect && bothBinsOk) ? disparityVal : null,
          unit: 'ms',
          isExploratory: true,
          sourceField: 'exploratoryDisparityDeltaMs',
          formulaId: 'FORMULA_V2_DISPARITY_DELTA_MS',
          validCount: rt90.length + rt180.length,
          requiredMin: 4,
          requiresPlan: true,
          blockedByMalformed: malformedOn4BlockCorrect,
          customReason:
              bothBinsOk ? null : AnalyticsConstants.eligInsufficientAngleBins,
          extraWarnings: rtQualityWarnings,
          traceParameters: const {
            'includedRotationAnglesIn90DegBin': [90, 270],
            'includedRotationAnglesIn180DegBin': [180],
            'excludedComplexityBlocks': [5],
            'excludedRotationAngles': <int>[],
          },
        );
    }

    final isExploratoryActivity =
        s.activityCode == ActivityCodes.executiveCueSwitch ||
        s.activityCode == ActivityCodes.executiveStepSequencing ||
        s.activityCode == ActivityCodes.visuospatialPatternMatrix ||
        s.activityCode == ActivityCodes.visuospatialMentalRotation;

    return ActivityAnalytics(
      sessionId: s.id,
      activityCode: s.activityCode,
      activityVersion: s.activityVersion,
      domainId: ActivityCodes.domainFor(s.activityCode),
      trialSeed: s.trialSeed,
      isExploratoryActivity: isExploratoryActivity,
      metrics: metrics,
      tierBreakdown: tierBreakdown,
      timeoutReasonCounts: timeoutReasonCounts,
      warningCodes:
          report.issues
              .where((i) => i.severity != DataQualitySeverity.info)
              .map((i) => i.code)
              .toList(),
    );
  }

  static double _sumPayloadRatios(
    List<AssessmentResponseRecord> responses,
    Map<String, Map<String, dynamic>> payloads,
    String field,
  ) {
    var total = 0.0;
    for (final r in responses) {
      final v = payloads[r.trialKey]?[field];
      if (v is num && v.isFinite) total += v.toDouble();
    }
    return total;
  }

  static int _sumPayloadInt(
    Map<String, Map<String, dynamic>> payloads,
    String field,
  ) {
    var total = 0;
    for (final p in payloads.values) {
      final v = p[field];
      if (v is int) total += v;
    }
    return total;
  }

  static Map<String, Map<String, Object?>> _buildTierBreakdown({
    required SessionPlan? plan,
    required List<AssessmentResponseRecord> responses,
    required Map<String, Map<String, dynamic>> payloads,
  }) {
    final out = SplayTreeMap<String, Map<String, Object?>>();
    if (plan != null) {
      final respByKey = {for (final r in responses) r.trialKey: r};
      for (final t in plan.trials) {
        final key = 'tier_${t.tier}';
        final prev = out[key] ?? {'scheduled': 0, 'recorded': 0, 'correct': 0};
        final r = respByKey[t.trialKey];
        out[key] = {
          'scheduled': (prev['scheduled'] as int) + 1,
          'recorded': (prev['recorded'] as int) + (r != null ? 1 : 0),
          'correct':
              (prev['correct'] as int) +
              (r != null && !r.isMissed && r.isCorrect ? 1 : 0),
        };
      }
      return out;
    }

    for (final r in responses) {
      final tier = payloads[r.trialKey]?['tier'];
      if (tier is! int) continue;
      final key = 'tier_$tier';
      final prev = out[key] ?? {'recorded': 0, 'correct': 0};
      out[key] = {
        'recorded': (prev['recorded'] as int) + 1,
        'correct':
            (prev['correct'] as int) + (!r.isMissed && r.isCorrect ? 1 : 0),
      };
    }
    return out;
  }
}
