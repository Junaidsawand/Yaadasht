import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/features/analytics/analysis_result_model.dart';
import 'package:yaadasht_app/features/analytics/analytics_repository.dart';
import 'package:yaadasht_app/features/analytics/data_quality_validator.dart';
import 'package:yaadasht_app/features/analytics/performance_aggregator.dart';
import 'package:yaadasht_app/features/assessments/attention/attention_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/executive/executive_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/memory/memory_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/shared/assessment_models.dart';
import 'package:yaadasht_app/features/assessments/visuospatial/visuospatial_trial_generator.dart';

void main() {
  const noPrior = PriorSessionBookkeeping(
    priorSessionRecordCount: 0,
    priorSessionsWithRecordedTrialsCount: 0,
    priorAssistedWithRecordedTrialsCount: 0,
    priorCompletedSessionCount: 0,
  );

  AssessmentSessionRecord sessionFor(
    SessionPlan plan, {
    String id = 's1',
    int activeMs = 20000,
    int? totalMs = 20000,
    bool includePlan = true,
  }) {
    return AssessmentSessionRecord(
      id: id,
      profileId: 'p1',
      assessmentTypeId: ActivityCodes.domainFor(plan.activityCode),
      activityCode: plan.activityCode,
      activityVersion: plan.activityVersion,
      trialSeed: plan.trialSeed,
      sessionPlanJson: includePlan ? plan.toJsonString() : null,
      activeElapsedMs: activeMs,
      localeUsed: 'en',
      assistedByCaregiver: false,
      status: 'completed',
      startedAt: 10000,
      completedAt: 35000,
      totalDurationMs: totalMs,
    );
  }

  AssessmentResponseRecord resp(
    PlannedTrial t, {
    bool isCorrect = true,
    bool isMissed = false,
    int rtMs = 800,
    Map<String, Object?>? payload,
    bool rawNullPayload = false,
  }) {
    return AssessmentResponseRecord(
      id: 'r_${t.trialKey}',
      sessionId: 's1',
      trialKey: t.trialKey,
      sequenceOrder: t.sequenceOrder,
      attemptNumber: 1,
      isCorrect: isCorrect,
      isMissed: isMissed,
      responseTimeMs: rtMs,
      responsePayloadJson: rawNullPayload ? null : jsonEncode(payload),
      respondedAt: 11000 + t.sequenceOrder * 1000,
    );
  }

  test(
    'withholds consistency on 1 RT, meanRt == 0, and when planVerified == false',
    () {
      final plan = ExecutiveTrialGenerator.generateStepSequencingPlan(42);

      // Case 1: Only 1 valid timed response.
      final oneRt = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: sessionFor(plan),
          responses: [
            resp(
              plan.trials.first,
              rtMs: 1200,
              payload: {
                'positionalMatchRatio': 1.0,
                'firstResponseLatencyMs': 400,
                'distractorIntrusionCount': 0,
              },
            ),
          ],
        ),
      );
      final oneRtAgg = PerformanceAggregator.aggregateSession(
        validated: oneRt,
        prior: noPrior,
      );
      final c1 = oneRtAgg.commonMetrics['session.response_consistency_index']!;
      expect(c1.value, isNull);
      expect(
        c1.eligibility.reasonCode,
        AnalyticsConstants.eligInsufficientRtForDispersion,
      );

      // Case 2: Multiple valid responses all with 0ms RT -> meanRt == 0 -> withheld!
      final zeroMean = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: sessionFor(plan),
          responses: [
            for (final t in plan.trials)
              resp(
                t,
                rtMs: 0,
                payload: {
                  'positionalMatchRatio': 1.0,
                  'firstResponseLatencyMs': 0,
                  'distractorIntrusionCount': 0,
                },
              ),
          ],
        ),
      );
      final zeroMeanAgg = PerformanceAggregator.aggregateSession(
        validated: zeroMean,
        prior: noPrior,
      );
      final c2 =
          zeroMeanAgg.commonMetrics['session.response_consistency_index']!;
      expect(c2.value, isNull);
      expect(
        c2.eligibility.reasonCode,
        AnalyticsConstants.eligUndefinedZeroMeanRt,
      );

      // Case 3: Missing plan -> consistency strictly withheld even with 6 responses!
      final noPlan = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: sessionFor(plan, includePlan: false),
          responses: [
            for (final t in plan.trials)
              resp(
                t,
                rtMs: 900,
                payload: {
                  'positionalMatchRatio': 1.0,
                  'firstResponseLatencyMs': 300,
                  'distractorIntrusionCount': 0,
                },
              ),
          ],
        ),
      );
      final noPlanAgg = PerformanceAggregator.aggregateSession(
        validated: noPlan,
        prior: noPrior,
      );
      final c3 =
          noPlanAgg.commonMetrics['session.response_consistency_index']!;
      expect(c3.value, isNull);
      expect(
        c3.eligibility.reasonCode,
        AnalyticsConstants.eligMissingPlanRequired,
      );
      expect(noPlanAgg.commonMetrics['session.mean_rt_ms']!.isAvailable, isTrue);
    },
  );

  test(
    'Worked Example A: incomplete V1 (6/8) uses scheduled denominator 8 and flags FA subset',
    () {
      final plan = VisuospatialTrialGenerator.generatePatternMatrixPlan(314);
      final responses = <AssessmentResponseRecord>[
        for (var i = 0; i < 5; i++)
          resp(
            plan.trials[i],
            payload: {
              'hits': 3,
              'omissions': 0,
              'falseAlarms': 0,
              'partialPatternRatio': 1.0,
              'jaccardOverlap': 1.0,
            },
          ),
        // Trial 5 (t6): timeout_before_confirm 2 hits out of 4 + 1 false alarm => 50% partial, 40% Jaccard
        resp(
          plan.trials[5],
          isCorrect: false,
          isMissed: true,
          rtMs: plan.trials[5].responseWindowMs,
          payload: {
            'hits': 2,
            'omissions': 2,
            'falseAlarms': 1,
            'partialPatternRatio': 0.5,
            'jaccardOverlap': 0.4,
            'timeoutReason': 'timeout_before_confirm',
          },
        ),
        // Trials 6 and 7 missing completely.
      ];

      final validated = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: sessionFor(plan),
          responses: responses,
        ),
      );
      final agg = PerformanceAggregator.aggregateSession(
        validated: validated,
        prior: noPrior,
      );

      expect(agg.commonMetrics['session.scheduled_accuracy_pct']!.value, closeTo(62.5, 1e-6));
      expect(agg.commonMetrics['session.attempted_accuracy_pct']!.value, closeTo(100.0, 1e-6));
      expect(agg.commonMetrics['session.completion_rate_pct']!.value, closeTo(62.5, 1e-6));

      final partial = agg.metricById('vis_matrix.partial_pattern_pct')!;
      final jaccard = agg.metricById('vis_matrix.jaccard_overlap_pct')!;
      final fa = agg.metricById('vis_matrix.total_false_alarms')!;

      expect(partial.value, closeTo(68.75, 1e-6));
      expect(partial.eligibility.status, EligibilityStatus.eligibleWithWarnings);
      expect(partial.prototypeValidationStatus, AnalyticsConstants.prototypeValidationStatus);
      expect(jaccard.value, closeTo(67.5, 1e-6));
      expect(fa.value, 1.0);
      expect(fa.eligibility.warningCodes, contains(AnalyticsConstants.eligWarnRecordedSubsetOnly));
    },
  );

  test(
    'Worked Example B: incomplete E1 reconstructs scheduled repeat/switch denominators from plan',
    () {
      final plan = ExecutiveTrialGenerator.generateCueSwitchPlan(2);
      final responses = <AssessmentResponseRecord>[];
      var skippedOneRepeat = false;
      var explicitMissedOneSwitch = false;
      var fastIncorrectOneSwitch = false;

      const repRts = [800, 850, 820, 810];
      const swRts = [950, 990, 960, 980];
      var repIdx = 0;
      var swIdx = 0;

      for (final t in plan.trials) {
        final trans = t.payload['transitionType'] as String;
        if (trans == 'baseline_first') {
          responses.add(
            resp(t, rtMs: 900, payload: {'transitionType': trans}),
          );
        } else if (trans == 'repeat') {
          if (!skippedOneRepeat) {
            skippedOneRepeat = true;
            continue; // missing response row for 1 repeat
          }
          responses.add(
            resp(t, rtMs: repRts[repIdx++], payload: {'transitionType': trans}),
          );
        } else {
          if (!explicitMissedOneSwitch) {
            explicitMissedOneSwitch = true;
            responses.add(
              resp(
                t,
                isCorrect: false,
                isMissed: true,
                rtMs: t.responseWindowMs,
                payload: {
                  'transitionType': trans,
                  'timeoutReason': 'timeout_no_input',
                },
              ),
            );
          } else if (!fastIncorrectOneSwitch) {
            fastIncorrectOneSwitch = true;
            responses.add(
              resp(
                t,
                isCorrect: false,
                isMissed: false,
                rtMs: 700,
                payload: {'transitionType': trans},
              ),
            );
          } else {
            responses.add(
              resp(t, rtMs: swRts[swIdx++], payload: {'transitionType': trans}),
            );
          }
        }
      }

      final validated = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: sessionFor(plan),
          responses: responses,
        ),
      );
      final agg = PerformanceAggregator.aggregateSession(
        validated: validated,
        prior: noPrior,
      );

      expect(agg.metricById('exec_switch.repeat_accuracy_pct')!.value, closeTo(80.0, 1e-6));
      expect(agg.metricById('exec_switch.switch_accuracy_pct')!.value, closeTo(66.666667, 1e-4));
      expect(agg.metricById('exec_switch.repeat_mean_rt_ms')!.value, closeTo(820.0, 1e-6));
      expect(agg.metricById('exec_switch.switch_mean_rt_ms')!.value, closeTo(970.0, 1e-6));
      expect(agg.metricById('exec_switch.switch_cost_rt_ms')!.value, closeTo(150.0, 1e-6));
      expect(
        agg.metricById('exec_switch.switch_cost_rt_ms')!.prototypeValidationStatus,
        AnalyticsConstants.prototypeValidationStatus,
      );
    },
  );

  test(
    'malformed non-missed payload withholds affected aggregate while retaining typed columns, and V2 folds 270 into 90 bin',
    () {
      final v2Plan = VisuospatialTrialGenerator.generateMentalRotationPlan(2025);
      // Case 1: Malformed payload on an incorrect attempted trial blocks V2 error counts.
      final malformedResponses = [
        for (var i = 0; i < v2Plan.trials.length; i++)
          resp(
            v2Plan.trials[i],
            isCorrect: i != 0,
            rtMs: 1100,
            rawNullPayload: i == 0,
            payload:
                i == 0
                    ? null
                    : {
                      'complexityBlocks': v2Plan.trials[i].payload['complexityBlocks'],
                      'angularDisparityDeg': v2Plan.trials[i].payload['angularDisparityDeg'],
                      'selectedRole': 'target',
                      'pickedMirrorError': false,
                    },
          ),
      ];
      final malValidated = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: sessionFor(v2Plan),
          responses: malformedResponses,
        ),
      );
      final malAgg = PerformanceAggregator.aggregateSession(
        validated: malValidated,
        prior: noPrior,
      );
      expect(malAgg.commonMetrics['session.scheduled_accuracy_pct']!.isAvailable, isTrue);
      expect(malAgg.metricById('vis_rot.mirror_error_count')!.value, isNull);
      expect(
        malAgg.metricById('vis_rot.mirror_error_count')!.eligibility.reasonCode,
        AnalyticsConstants.eligMalformedPayloadBlocksMetric,
      );

      // Case 2: Valid V2 session verifies [90, 270] -> 90 bin vs [180] and Tier 3 5-block exclusion.
      final v2Responses = [
        for (final t in v2Plan.trials)
          resp(
            t,
            isCorrect: true,
            // Give 90 & 270 (4-block) = 1000ms, 180 (4-block) = 1600ms, 5-block = 4000ms.
            rtMs:
                (t.payload['complexityBlocks'] == 5)
                    ? 4000
                    : (t.payload['angularDisparityDeg'] == 180 ? 1600 : 1000),
            payload: {
              'complexityBlocks': t.payload['complexityBlocks'],
              'angularDisparityDeg': t.payload['angularDisparityDeg'],
              'selectedRole': 'target',
              'pickedMirrorError': false,
            },
          ),
      ];
      final v2Validated = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: sessionFor(v2Plan),
          responses: v2Responses,
        ),
      );
      final v2Agg = PerformanceAggregator.aggregateSession(
        validated: v2Validated,
        prior: noPrior,
      );
      final disp = v2Agg.metricById('vis_rot.disparity_delta_ms')!;
      expect(disp.value, closeTo(600.0, 1e-6));
      expect(disp.traceParameters['includedRotationAnglesIn90DegBin'], [90, 270]);
      expect(disp.traceParameters['excludedComplexityBlocks'], [5]);
      expect(disp.traceParameters['excludedRotationAngles'], isEmpty);
    },
  );

  test(
    'Payload-integrity matrix handles explicit-timeout malformed & valid partial payloads across M1, A1, E2, V1, and V2 while retaining typed/plan metrics',
    () {
      // Case A: Explicit timeout + malformed payload alongside valid payloads (M1, A1, E2, V1, V2).
      final m1Plan = MemoryTrialGenerator.generateObjectRecallPlan(42);
      final m1Responses = [
        resp(
          m1Plan.trials[0],
          isCorrect: false,
          isMissed: true,
          rtMs: m1Plan.trials[0].responseWindowMs,
          rawNullPayload: true, // explicit timeout with malformed payload
        ),
        for (var i = 1; i < m1Plan.trials.length; i++)
          resp(
            m1Plan.trials[i],
            payload: {
              'partialRecallRatio': 1.0,
              'hits': 2,
              'omissions': 0,
              'falsePositives': 0,
            },
          ),
      ];
      final m1Agg = PerformanceAggregator.aggregateSession(
        validated: DataQualityValidator.validate(
          PersistedSessionTelemetry(session: sessionFor(m1Plan), responses: m1Responses),
        ),
        prior: noPrior,
      );
      expect(m1Agg.commonMetrics['session.scheduled_accuracy_pct']!.isAvailable, isTrue);
      expect(m1Agg.commonMetrics['session.attempted_accuracy_pct']!.isAvailable, isTrue);
      expect(m1Agg.commonMetrics['session.mean_rt_ms']!.isAvailable, isTrue);
      expect(m1Agg.metricById('mem_recall.tier_1_accuracy_pct')!.isAvailable, isTrue);
      expect(m1Agg.metricById('mem_recall.mean_partial_recall_pct')!.value, isNull);
      expect(
        m1Agg.metricById('mem_recall.mean_partial_recall_pct')!.eligibility.reasonCode,
        AnalyticsConstants.eligMalformedPayloadBlocksMetric,
      );
      expect(m1Agg.metricById('mem_recall.total_hits')!.value, isNull);

      final a1Plan = AttentionTrialGenerator.generateTargetScanPlan(42);
      final a1Responses = [
        resp(
          a1Plan.trials[0],
          isCorrect: false,
          isMissed: true,
          rtMs: a1Plan.trials[0].responseWindowMs,
          rawNullPayload: true,
        ),
        for (var i = 1; i < a1Plan.trials.length; i++)
          resp(
            a1Plan.trials[i],
            payload: {
              'partialHitRatio': 1.0,
              'hits': 2,
              'omissions': 0,
              'commissionErrors': 0,
            },
          ),
      ];
      final a1Agg = PerformanceAggregator.aggregateSession(
        validated: DataQualityValidator.validate(
          PersistedSessionTelemetry(session: sessionFor(a1Plan), responses: a1Responses),
        ),
        prior: noPrior,
      );
      expect(a1Agg.commonMetrics['session.scheduled_accuracy_pct']!.isAvailable, isTrue);
      expect(a1Agg.metricById('att_scan.tier_1_accuracy_pct')!.isAvailable, isTrue);
      expect(a1Agg.metricById('att_scan.mean_partial_hit_pct')!.value, isNull);
      expect(
        a1Agg.metricById('att_scan.commission_errors')!.eligibility.reasonCode,
        AnalyticsConstants.eligMalformedPayloadBlocksMetric,
      );

      final e2Plan = ExecutiveTrialGenerator.generateStepSequencingPlan(42);
      final e2Responses = [
        resp(
          e2Plan.trials[0],
          isCorrect: false,
          isMissed: true,
          rtMs: e2Plan.trials[0].responseWindowMs,
          rawNullPayload: true,
        ),
        for (var i = 1; i < e2Plan.trials.length; i++)
          resp(
            e2Plan.trials[i],
            payload: {
              'positionalMatchRatio': 1.0,
              'firstResponseLatencyMs': 350,
              'distractorIntrusionCount': 0,
            },
          ),
      ];
      final e2Agg = PerformanceAggregator.aggregateSession(
        validated: DataQualityValidator.validate(
          PersistedSessionTelemetry(session: sessionFor(e2Plan), responses: e2Responses),
        ),
        prior: noPrior,
      );
      expect(e2Agg.commonMetrics['session.scheduled_accuracy_pct']!.isAvailable, isTrue);
      expect(e2Agg.metricById('exec_seq.positional_match_pct')!.value, isNull);
      expect(e2Agg.metricById('exec_seq.first_response_latency_ms')!.value, isNull);
      expect(e2Agg.metricById('exec_seq.distractor_intrusions')!.value, isNull);

      final v1Plan = VisuospatialTrialGenerator.generatePatternMatrixPlan(42);
      final v1Responses = [
        resp(
          v1Plan.trials[0],
          isCorrect: false,
          isMissed: true,
          rtMs: v1Plan.trials[0].responseWindowMs,
          rawNullPayload: true,
        ),
        for (var i = 1; i < v1Plan.trials.length; i++)
          resp(
            v1Plan.trials[i],
            payload: {
              'hits': 3,
              'omissions': 0,
              'falseAlarms': 0,
              'partialPatternRatio': 1.0,
              'jaccardOverlap': 1.0,
            },
          ),
      ];
      final v1Agg = PerformanceAggregator.aggregateSession(
        validated: DataQualityValidator.validate(
          PersistedSessionTelemetry(session: sessionFor(v1Plan), responses: v1Responses),
        ),
        prior: noPrior,
      );
      expect(v1Agg.commonMetrics['session.scheduled_accuracy_pct']!.isAvailable, isTrue);
      expect(v1Agg.metricById('vis_matrix.partial_pattern_pct')!.value, isNull);
      expect(v1Agg.metricById('vis_matrix.jaccard_overlap_pct')!.value, isNull);
      expect(v1Agg.metricById('vis_matrix.total_hits')!.value, isNull);

      // V2: explicit timeout cannot have distractor selection -> mirror_error_count remains available over valid rows.
      final v2Plan = VisuospatialTrialGenerator.generateMentalRotationPlan(2025);
      final v2TimeoutMalformed = [
        resp(
          v2Plan.trials[0],
          isCorrect: false,
          isMissed: true,
          rtMs: v2Plan.trials[0].responseWindowMs,
          rawNullPayload: true,
        ),
        for (var i = 1; i < v2Plan.trials.length; i++)
          resp(
            v2Plan.trials[i],
            isCorrect: i != 1,
            rtMs: 1100,
            payload: {
              'complexityBlocks': v2Plan.trials[i].payload['complexityBlocks'],
              'angularDisparityDeg': v2Plan.trials[i].payload['angularDisparityDeg'],
              'selectedRole': i == 1 ? 'mirror' : 'target',
              'pickedMirrorError': i == 1,
            },
          ),
      ];
      final v2Agg = PerformanceAggregator.aggregateSession(
        validated: DataQualityValidator.validate(
          PersistedSessionTelemetry(session: sessionFor(v2Plan), responses: v2TimeoutMalformed),
        ),
        prior: noPrior,
      );
      expect(v2Agg.metricById('vis_rot.mirror_error_count')!.value, 1.0);
      expect(v2Agg.commonMetrics['session.scheduled_accuracy_pct']!.isAvailable, isTrue);

      // Case B: Explicit timeout + valid partial payload retains M1, A1, E2 partial scores cleanly.
      final e2PartialTimeout = [
        resp(
          e2Plan.trials[0],
          isCorrect: false,
          isMissed: true,
          rtMs: e2Plan.trials[0].responseWindowMs,
          payload: {
            'positionalMatchRatio': 0.5,
            'firstResponseLatencyMs': 420,
            'distractorIntrusionCount': 1,
            'timeoutReason': 'timeout_partial_sequence',
          },
        ),
        for (var i = 1; i < e2Plan.trials.length; i++)
          resp(
            e2Plan.trials[i],
            payload: {
              'positionalMatchRatio': 1.0,
              'firstResponseLatencyMs': 300,
              'distractorIntrusionCount': 0,
            },
          ),
      ];
      final e2PartialAgg = PerformanceAggregator.aggregateSession(
        validated: DataQualityValidator.validate(
          PersistedSessionTelemetry(session: sessionFor(e2Plan), responses: e2PartialTimeout),
        ),
        prior: noPrior,
      );
      expect(e2PartialAgg.metricById('exec_seq.positional_match_pct')!.value, closeTo((550 / 6), 1e-6));
      expect(e2PartialAgg.metricById('exec_seq.first_response_latency_ms')!.value, closeTo(320.0, 1e-6));
      expect(e2PartialAgg.metricById('exec_seq.distractor_intrusions')!.value, 1.0);

      // Case C: Non-missed response with valid {} JSON or wrong field types alongside valid payloads
      // withholds payload-derived aggregates while retaining typed DB + plan metrics.
      final m1EmptyJsonResponses = [
        resp(m1Plan.trials[0], isCorrect: true, payload: const {}),
        for (var i = 1; i < m1Plan.trials.length; i++)
          resp(
            m1Plan.trials[i],
            payload: {
              'partialRecallRatio': 1.0,
              'hits': 2,
              'omissions': 0,
              'falsePositives': 0,
            },
          ),
      ];
      final m1EmptyAgg = PerformanceAggregator.aggregateSession(
        validated: DataQualityValidator.validate(
          PersistedSessionTelemetry(session: sessionFor(m1Plan), responses: m1EmptyJsonResponses),
        ),
        prior: noPrior,
      );
      expect(m1EmptyAgg.commonMetrics['session.scheduled_accuracy_pct']!.value, 100.0);
      expect(m1EmptyAgg.metricById('mem_recall.tier_1_accuracy_pct')!.isAvailable, isTrue);
      expect(
        m1EmptyAgg.metricById('mem_recall.mean_partial_recall_pct')!.eligibility.reasonCode,
        AnalyticsConstants.eligMalformedPayloadBlocksMetric,
      );

      final v1WrongTypeResponses = [
        resp(
          v1Plan.trials[0],
          isCorrect: true,
          payload: {
            'hits': 'three', // wrong type
            'omissions': 0,
            'falseAlarms': 0,
            'partialPatternRatio': 1.0,
            'jaccardOverlap': 1.0,
          },
        ),
        for (var i = 1; i < v1Plan.trials.length; i++)
          resp(
            v1Plan.trials[i],
            payload: {
              'hits': 3,
              'omissions': 0,
              'falseAlarms': 0,
              'partialPatternRatio': 1.0,
              'jaccardOverlap': 1.0,
            },
          ),
      ];
      final v1WrongAgg = PerformanceAggregator.aggregateSession(
        validated: DataQualityValidator.validate(
          PersistedSessionTelemetry(session: sessionFor(v1Plan), responses: v1WrongTypeResponses),
        ),
        prior: noPrior,
      );
      expect(v1WrongAgg.commonMetrics['session.scheduled_accuracy_pct']!.value, 100.0);
      expect(
        v1WrongAgg.metricById('vis_matrix.jaccard_overlap_pct')!.eligibility.reasonCode,
        AnalyticsConstants.eligMalformedPayloadBlocksMetric,
      );
    },
  );

  test(
    'verifies V2 <2 disparity bin count reporting, RT warning propagation, and missing-plan withholding across activities',
    () {
      // 1. V2 with 2 valid 4-block 90/270 trials and only 1 valid 4-block 180 trial -> validObservationCount == 3.
      final v2Plan = VisuospatialTrialGenerator.generateMentalRotationPlan(2025);
      final v2Shortfall = [
        for (var i = 0; i < v2Plan.trials.length; i++)
          resp(
            v2Plan.trials[i],
            isCorrect: (v2Plan.trials[i].payload['complexityBlocks'] == 4 &&
                    v2Plan.trials[i].payload['angularDisparityDeg'] == 180)
                ? i == v2Plan.trials.indexWhere(
                      (t) =>
                          t.payload['complexityBlocks'] == 4 &&
                          t.payload['angularDisparityDeg'] == 180,
                    )
                : true,
            rtMs: i == 0 ? 45 : 1200, // i == 0 also triggers fastRtCount
            payload: {
              'complexityBlocks': v2Plan.trials[i].payload['complexityBlocks'],
              'angularDisparityDeg': v2Plan.trials[i].payload['angularDisparityDeg'],
              'selectedRole': 'target',
              'pickedMirrorError': false,
            },
          ),
      ];
      // Force only 1 correct trial in 180° (others in 90° remain 4 trials = 4, +1 = 5 valid 4-block).
      final v2ShortValidated = DataQualityValidator.validate(
        PersistedSessionTelemetry(session: sessionFor(v2Plan), responses: v2Shortfall),
      );
      final v2ShortAgg = PerformanceAggregator.aggregateSession(
        validated: v2ShortValidated,
        prior: noPrior,
      );
      final disp = v2ShortAgg.metricById('vis_rot.disparity_delta_ms')!;
      expect(disp.value, isNull);
      expect(disp.eligibility.reasonCode, AnalyticsConstants.eligInsufficientAngleBins);
      expect(disp.eligibility.validObservationCount, 5); // 4 in 90/270 + 1 in 180

      // RT fast warning propagates cleanly into RT MetricObservations.
      final meanRtObs = v2ShortAgg.commonMetrics['session.mean_rt_ms']!;
      expect(meanRtObs.eligibility.status, EligibilityStatus.eligibleWithWarnings);
      expect(
        meanRtObs.eligibility.warningCodes,
        contains(AnalyticsConstants.dqWarnFastOrZeroRt),
      );

      // 2. Missing plan withholds M1 partial recall, tier accuracies, and E1 metrics cleanly.
      final m1Plan = MemoryTrialGenerator.generateObjectRecallPlan(42);
      final m1NoPlan = PerformanceAggregator.aggregateSession(
        validated: DataQualityValidator.validate(
          PersistedSessionTelemetry(
            session: sessionFor(m1Plan, includePlan: false),
            responses: [
              for (final t in m1Plan.trials)
                resp(
                  t,
                  payload: {
                    'partialRecallRatio': 1.0,
                    'hits': 2,
                    'omissions': 0,
                    'falsePositives': 0,
                  },
                ),
            ],
          ),
        ),
        prior: noPrior,
      );
      expect(
        m1NoPlan.metricById('mem_recall.mean_partial_recall_pct')!.eligibility.reasonCode,
        AnalyticsConstants.eligMissingPlanRequired,
      );
      expect(
        m1NoPlan.metricById('mem_recall.tier_1_accuracy_pct')!.eligibility.reasonCode,
        AnalyticsConstants.eligMissingPlanRequired,
      );
    },
  );
}
