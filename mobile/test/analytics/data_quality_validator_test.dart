import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/features/analytics/analysis_result_model.dart';
import 'package:yaadasht_app/features/analytics/analytics_repository.dart';
import 'package:yaadasht_app/features/analytics/data_quality_validator.dart';
import 'package:yaadasht_app/features/assessments/executive/executive_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/shared/assessment_models.dart';
import 'package:yaadasht_app/features/assessments/visuospatial/visuospatial_trial_generator.dart';

AssessmentSessionRecord makeSession({
  String id = 's1',
  String profileId = 'p1',
  String domain = 'visuospatial',
  String activityCode = ActivityCodes.visuospatialPatternMatrix,
  int activityVersion = 1,
  int trialSeed = 42,
  String? sessionPlanJson,
  int activeElapsedMs = 15000,
  int? totalDurationMs = 15000,
  String status = 'completed',
  int startedAt = 100000,
  int? completedAt = 400000,
  bool assistedByCaregiver = false,
  String localeUsed = 'en',
}) {
  return AssessmentSessionRecord(
    id: id,
    profileId: profileId,
    assessmentTypeId: domain,
    activityCode: activityCode,
    activityVersion: activityVersion,
    trialSeed: trialSeed,
    sessionPlanJson: sessionPlanJson,
    activeElapsedMs: activeElapsedMs,
    localeUsed: localeUsed,
    assistedByCaregiver: assistedByCaregiver,
    status: status,
    startedAt: startedAt,
    completedAt: completedAt,
    totalDurationMs: totalDurationMs,
  );
}

AssessmentResponseRecord makeResponse({
  String id = 'r1',
  String sessionId = 's1',
  required String trialKey,
  required int sequenceOrder,
  bool isCorrect = true,
  bool isMissed = false,
  int responseTimeMs = 900,
  Map<String, Object?>? payload,
  int respondedAt = 101000,
}) {
  return AssessmentResponseRecord(
    id: id,
    sessionId: sessionId,
    trialKey: trialKey,
    sequenceOrder: sequenceOrder,
    attemptNumber: 1,
    isCorrect: isCorrect,
    isMissed: isMissed,
    responseTimeMs: responseTimeMs,
    responsePayloadJson: payload == null ? null : jsonEncode(payload),
    respondedAt: respondedAt,
  );
}

void main() {
  test(
    'completed session with large wall-clock gap reports InterruptionStatus.unknown, never infers pause',
    () {
      final plan = VisuospatialTrialGenerator.generatePatternMatrixPlan(42);
      final responses = [
        for (final t in plan.trials)
          makeResponse(
            id: 'r_${t.sequenceOrder}',
            trialKey: t.trialKey,
            sequenceOrder: t.sequenceOrder,
            payload: {
              'tier': t.tier,
              'rows': t.payload['rows'],
              'cols': t.payload['cols'],
              'targetCount': (t.payload['targetCells'] as List).length,
              'selectedCount': (t.payload['targetCells'] as List).length,
              'hits': (t.payload['targetCells'] as List).length,
              'omissions': 0,
              'falseAlarms': 0,
              'partialPatternRatio': 1.0,
              'jaccardOverlap': 1.0,
            },
          ),
      ];

      // 300s wall-clock gap vs 15s activeElapsedMs on completed session.
      final session = makeSession(
        sessionPlanJson: plan.toJsonString(),
        activeElapsedMs: 15000,
        totalDurationMs: 15000,
        startedAt: 100000,
        completedAt: 400000,
      );

      final validated = DataQualityValidator.validate(
        PersistedSessionTelemetry(session: session, responses: responses),
      );

      expect(validated.report.interruptionStatus, InterruptionStatus.unknown);
      expect(
        validated.report.hasCode(AnalyticsConstants.dqContextInterruptionUnknown),
        isTrue,
      );
      expect(
        validated.report.hasCode(AnalyticsConstants.dqStatusCurrentlyPaused),
        isFalse,
      );
      expect(validated.report.durationVerified, isTrue);
      expect(validated.validatedDurationMs, 15000);
    },
  );

  test('paused session reports currentlyPaused and blocks analytics', () {
    final plan = VisuospatialTrialGenerator.generatePatternMatrixPlan(42);
    final session = makeSession(
      status: 'paused',
      totalDurationMs: null,
      completedAt: null,
      sessionPlanJson: plan.toJsonString(),
    );

    final validated = DataQualityValidator.validate(
      PersistedSessionTelemetry(session: session, responses: const []),
    );

    expect(
      validated.report.interruptionStatus,
      InterruptionStatus.currentlyPaused,
    );
    expect(validated.report.hasBlockingErrors, isTrue);
    expect(validated.validatedDurationMs, isNull);
  });

  test(
    'duration invariants withhold mismatched, negative, and null completed durations',
    () {
      final plan = ExecutiveTrialGenerator.generateCueSwitchPlan(42);
      final responses = [
        for (final t in plan.trials)
          makeResponse(
            id: 'r_${t.sequenceOrder}',
            trialKey: t.trialKey,
            sequenceOrder: t.sequenceOrder,
            payload: {'tier': t.tier, 'transitionType': t.payload['transitionType']},
          ),
      ];

      final mismatch = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: makeSession(
            activityCode: ActivityCodes.executiveCueSwitch,
            domain: 'executive',
            sessionPlanJson: plan.toJsonString(),
            activeElapsedMs: 12000,
            totalDurationMs: 18500,
          ),
          responses: responses,
        ),
      );
      expect(mismatch.report.durationVerified, isFalse);
      expect(
        mismatch.report.hasCode(AnalyticsConstants.dqDurationMismatch),
        isTrue,
      );
      expect(mismatch.validatedDurationMs, isNull);

      final missingDur = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: makeSession(
            activityCode: ActivityCodes.executiveCueSwitch,
            domain: 'executive',
            sessionPlanJson: plan.toJsonString(),
            activeElapsedMs: 12000,
            totalDurationMs: null,
          ),
          responses: responses,
        ),
      );
      expect(
        missingDur.report.hasCode(AnalyticsConstants.dqMissingTotalDuration),
        isTrue,
      );
      expect(missingDur.validatedDurationMs, isNull);

      final negativeDur = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: makeSession(
            activityCode: ActivityCodes.executiveCueSwitch,
            domain: 'executive',
            sessionPlanJson: plan.toJsonString(),
            activeElapsedMs: -5,
            totalDurationMs: -5,
          ),
          responses: responses,
        ),
      );
      expect(
        negativeDur.report.hasCode(AnalyticsConstants.dqNegativeDuration),
        isTrue,
      );
      expect(negativeDur.validatedDurationMs, isNull);
    },
  );

  test(
    'missing plan handles zero responses as blocking and excludes invalid/fast RT warnings accurately',
    () {
      final zeroNoPlan = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: makeSession(sessionPlanJson: null),
          responses: const [],
        ),
      );
      expect(zeroNoPlan.report.planVerified, isFalse);
      expect(zeroNoPlan.report.hasBlockingErrors, isTrue);
      expect(
        zeroNoPlan.report.hasCode(AnalyticsConstants.dqZeroRecordedResponses),
        isTrue,
      );

      // Unknown key + duplicate sequenceOrder trigger blocking errors.
      final plan = ExecutiveTrialGenerator.generateStepSequencingPlan(10);
      final badResponses = [
        makeResponse(
          id: 'r1',
          trialKey: plan.trials[0].trialKey,
          sequenceOrder: 0,
          responseTimeMs: 45, // < 100ms fast warning
        ),
        makeResponse(
          id: 'r2',
          trialKey: plan.trials[0].trialKey, // duplicate key
          sequenceOrder: 0,
          responseTimeMs: 900,
        ),
        makeResponse(
          id: 'r3',
          trialKey: 'foreign_key',
          sequenceOrder: 1,
          responseTimeMs: -10,
        ),
      ];
      final corrupted = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: makeSession(
            activityCode: ActivityCodes.executiveStepSequencing,
            domain: 'executive',
            sessionPlanJson: plan.toJsonString(),
          ),
          responses: badResponses,
        ),
      );
      expect(corrupted.report.hasBlockingErrors, isTrue);
      expect(corrupted.report.excludedDuplicateCount, 1);
      expect(corrupted.report.excludedUnknownTrialKeyCount, 1);
      expect(corrupted.report.fastRtCount, 1);
      expect(corrupted.report.excludedInvalidRtCount, 0);
    },
  );

  test(
    'enforces empty-plan handling, negative duration blocking, out-of-window RTs, and activity payload schema validation',
    () {
      // 1. Empty trials list in valid JSON keeps planVerified == false.
      final emptyPlan = SessionPlan(
        activityCode: ActivityCodes.memoryObjectRecall,
        activityVersion: 1,
        trialSeed: 1,
        trials: const [],
      );
      final emptyValidated = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: makeSession(
            activityCode: ActivityCodes.memoryObjectRecall,
            domain: 'memory',
            sessionPlanJson: emptyPlan.toJsonString(),
          ),
          responses: [
            makeResponse(
              trialKey: 't_custom',
              sequenceOrder: 0,
              payload: {
                'partialRecallRatio': 1.0,
                'hits': 2,
                'omissions': 0,
                'falsePositives': 0,
              },
            ),
          ],
        ),
      );
      expect(emptyValidated.report.planVerified, isFalse);
      expect(emptyValidated.report.excludedUnknownTrialKeyCount, 0);
      expect(
        emptyValidated.report.hasCode(AnalyticsConstants.dqMissingSessionPlan),
        isTrue,
      );

      // 2. Negative duration sets hasBlockingErrors == true consistent with error severity.
      final e1Plan = ExecutiveTrialGenerator.generateCueSwitchPlan(2);
      final negDurValidated = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: makeSession(
            activityCode: ActivityCodes.executiveCueSwitch,
            domain: 'executive',
            sessionPlanJson: e1Plan.toJsonString(),
            activeElapsedMs: -1,
            totalDurationMs: 1000,
          ),
          responses: [
            makeResponse(
              trialKey: e1Plan.trials.first.trialKey,
              sequenceOrder: 0,
              payload: {
                'transitionType': 'baseline_first',
                'selectedChoice': 'circle',
              },
            ),
          ],
        ),
      );
      expect(negDurValidated.report.hasBlockingErrors, isTrue);
      expect(
        negDurValidated.report.hasCode(AnalyticsConstants.dqNegativeDuration),
        isTrue,
      );

      // 3. Out-of-window RT emits DQ_WARN_RT_EXCEEDS_WINDOW cleanly.
      final outWindowValidated = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: makeSession(
            activityCode: ActivityCodes.executiveCueSwitch,
            domain: 'executive',
            sessionPlanJson: e1Plan.toJsonString(),
          ),
          responses: [
            makeResponse(
              trialKey: e1Plan.trials.first.trialKey,
              sequenceOrder: 0,
              responseTimeMs:
                  e1Plan.trials.first.responseWindowMs +
                  AnalyticsConstants.windowOverflowGraceMs +
                  500,
              payload: {
                'transitionType': 'baseline_first',
                'selectedChoice': 'circle',
              },
            ),
          ],
        ),
      );
      expect(outWindowValidated.report.outOfWindowRtCount, 1);
      expect(
        outWindowValidated.report.hasCode(AnalyticsConstants.dqWarnRtExceedsWindow),
        isTrue,
      );

      // 4. Schema checks reject {}, wrong field types, and out-of-range ratios while allowing valid partial timeouts.
      final e2Plan = ExecutiveTrialGenerator.generateStepSequencingPlan(42);
      final schemaValidated = DataQualityValidator.validate(
        PersistedSessionTelemetry(
          session: makeSession(
            activityCode: ActivityCodes.executiveStepSequencing,
            domain: 'executive',
            sessionPlanJson: e2Plan.toJsonString(),
          ),
          responses: [
            // Valid partial timeout (timeout_no_input permits firstResponseLatencyMs: null).
            makeResponse(
              id: 'r0',
              trialKey: e2Plan.trials[0].trialKey,
              sequenceOrder: 0,
              isCorrect: false,
              isMissed: true,
              responseTimeMs: e2Plan.trials[0].responseWindowMs,
              payload: {
                'positionalMatchRatio': 0.0,
                'firstResponseLatencyMs': null,
                'distractorIntrusionCount': 0,
                'timeoutReason': 'timeout_no_input',
              },
            ),
            // Syntactically valid JSON missing required keys ({}).
            makeResponse(
              id: 'r1',
              trialKey: e2Plan.trials[1].trialKey,
              sequenceOrder: 1,
              payload: const {},
            ),
            // Wrong type on distractorIntrusionCount + out-of-range ratio.
            makeResponse(
              id: 'r2',
              trialKey: e2Plan.trials[2].trialKey,
              sequenceOrder: 2,
              payload: {
                'positionalMatchRatio': 1.5,
                'firstResponseLatencyMs': 300,
                'distractorIntrusionCount': 'none',
              },
            ),
            // Non-missed with null firstResponseLatencyMs -> invalid.
            makeResponse(
              id: 'r3',
              trialKey: e2Plan.trials[3].trialKey,
              sequenceOrder: 3,
              payload: {
                'positionalMatchRatio': 1.0,
                'firstResponseLatencyMs': null,
                'distractorIntrusionCount': 0,
              },
            ),
          ],
        ),
      );
      expect(schemaValidated.matchedResponses.length, 4);
      expect(schemaValidated.decodedPayloadsByTrialKey.keys, [
        e2Plan.trials[0].trialKey,
      ]);
      expect(schemaValidated.malformedPayloadTrialKeys, {
        e2Plan.trials[1].trialKey,
        e2Plan.trials[2].trialKey,
        e2Plan.trials[3].trialKey,
      });
    },
  );
}
