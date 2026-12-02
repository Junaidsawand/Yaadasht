import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/core/database/assessment_repository.dart';
import 'package:yaadasht_app/core/database/profile_repository.dart';
import 'package:yaadasht_app/features/analytics/feature_extractor.dart';
import 'package:yaadasht_app/features/assessments/executive/executive_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/shared/assessment_models.dart';

void main() {
  AssessmentResponseRecord makeResponse({
    required String key,
    required int order,
    required bool isCorrect,
    required bool isMissed,
    required int rtMs,
    Map<String, Object?>? payload,
  }) {
    return AssessmentResponseRecord(
      id: 'r-$order',
      sessionId: 's-1',
      trialKey: key,
      sequenceOrder: order,
      attemptNumber: 1,
      isCorrect: isCorrect,
      isMissed: isMissed,
      responseTimeMs: rtMs,
      responsePayloadJson: payload != null ? jsonEncode(payload) : null,
      respondedAt: 1000 + order,
    );
  }

  test('computes exact population SD, median, accuracy, and consistency index', () {
    final responses = [
      makeResponse(
        key: 't1',
        order: 0,
        isCorrect: true,
        isMissed: false,
        rtMs: 1000,
        payload: {'tier': 1, 'partialRecallRatio': 1.0},
      ),
      makeResponse(
        key: 't2',
        order: 1,
        isCorrect: false,
        isMissed: false,
        rtMs: 2000,
        payload: {'tier': 1, 'partialRecallRatio': 0.5},
      ),
      makeResponse(
        key: 't3',
        order: 2,
        isCorrect: true,
        isMissed: false,
        rtMs: 3000,
        payload: {'tier': 2, 'partialRecallRatio': 1.0},
      ),
      makeResponse(
        key: 't4',
        order: 3,
        isCorrect: false,
        isMissed: true,
        rtMs: 20000,
        payload: {'tier': 2, 'partialRecallRatio': 0.0},
      ),
    ];

    final features = FeatureExtractor.extract(
      activityCode: ActivityCodes.memoryObjectRecall,
      activityVersion: 1,
      totalScheduledTrials: 4,
      responses: responses,
      completionTimeMs: 32000,
    );

    expect(features.correctCount, 2);
    expect(features.incorrectCount, 1);
    expect(features.missedCount, 1);
    expect(features.validTimedResponseCount, 3);
    expect(features.accuracyPct, closeTo(50.0, 0.001));
    expect(features.meanRtMs, closeTo(2000.0, 0.001));
    expect(features.medianRtMs, closeTo(2000.0, 0.001));

    // Population SD of [1000, 2000, 3000] = sqrt((1000^2 + 0 + 1000^2)/3)
    final expectedPopSd = math.sqrt((1000000.0 + 1000000.0) / 3.0);
    expect(features.rtStdMs, closeTo(expectedPopSd, 0.01));

    final cv = expectedPopSd / 2000.0;
    final expectedConsistency = 100.0 * (1.0 - cv) * (1.0 - 0.25);
    expect(features.responseConsistencyIndex, closeTo(expectedConsistency, 0.05));
    expect(features.summaryBand, 'session_completed_with_timeouts');
    expect(features.explanationMap['rtMetricsAvailable'], isTrue);
    expect(features.explanationMap['dispersionDefined'], isTrue);
    expect(features.explanationMap['meanPartialRecallPct'], closeTo(62.5, 0.01));
  });

  test('handles all-missed / zero valid timed responses safely', () {
    final responses = [
      makeResponse(
        key: 't1',
        order: 0,
        isCorrect: false,
        isMissed: true,
        rtMs: 15000,
      ),
      makeResponse(
        key: 't2',
        order: 1,
        isCorrect: false,
        isMissed: true,
        rtMs: 15000,
      ),
    ];

    final features = FeatureExtractor.extract(
      activityCode: ActivityCodes.attentionTargetScan,
      activityVersion: 1,
      totalScheduledTrials: 2,
      responses: responses,
      completionTimeMs: 30000,
    );

    expect(features.correctCount, 0);
    expect(features.incorrectCount, 0);
    expect(features.missedCount, 2);
    expect(features.validTimedResponseCount, 0);
    expect(features.accuracyPct, 0.0);
    expect(features.meanRtMs, 0.0);
    expect(features.medianRtMs, 0.0);
    expect(features.rtStdMs, 0.0);
    expect(features.responseConsistencyIndex, 0.0);
    expect(features.summaryBand, 'session_zero_timed_responses');
    expect(features.explanationMap['rtMetricsAvailable'], isFalse);
    expect(features.explanationMap['dispersionDefined'], isFalse);
  });

  test('handles single valid timed response without division-by-zero', () {
    final responses = [
      makeResponse(
        key: 't1',
        order: 0,
        isCorrect: true,
        isMissed: false,
        rtMs: 1450,
      ),
      makeResponse(
        key: 't2',
        order: 1,
        isCorrect: false,
        isMissed: true,
        rtMs: 15000,
      ),
    ];

    final features = FeatureExtractor.extract(
      activityCode: ActivityCodes.memoryPairMatch,
      activityVersion: 1,
      totalScheduledTrials: 2,
      responses: responses,
      completionTimeMs: 16450,
    );

    expect(features.validTimedResponseCount, 1);
    expect(features.meanRtMs, 1450.0);
    expect(features.medianRtMs, 1450.0);
    expect(features.rtStdMs, 0.0);
    expect(features.responseConsistencyIndex, closeTo(50.0, 0.01));
    expect(features.explanationMap['rtMetricsAvailable'], isTrue);
    expect(features.explanationMap['dispersionDefined'], isFalse);
  });

  test('computes even-count median accurately', () {
    final responses = [
      makeResponse(key: 't1', order: 0, isCorrect: true, isMissed: false, rtMs: 1200),
      makeResponse(key: 't2', order: 1, isCorrect: true, isMissed: false, rtMs: 1800),
      makeResponse(key: 't3', order: 2, isCorrect: true, isMissed: false, rtMs: 2200),
      makeResponse(key: 't4', order: 3, isCorrect: true, isMissed: false, rtMs: 4000),
    ];

    final features = FeatureExtractor.extract(
      activityCode: ActivityCodes.attentionRuleDiscrimination,
      activityVersion: 1,
      totalScheduledTrials: 4,
      responses: responses,
      completionTimeMs: 9200,
    );

    expect(features.medianRtMs, closeTo(2000.0, 0.001));
    expect(features.summaryBand, 'session_completed_all_responded');
  });

  test('E1 extracts repeat vs switch metrics and enforces >=2 valid-RT guard', () {
    final fullResponses = [
      makeResponse(key: 't1', order: 0, isCorrect: true, isMissed: false, rtMs: 900, payload: {'transitionType': 'baseline_first'}),
      makeResponse(key: 't2', order: 1, isCorrect: true, isMissed: false, rtMs: 1000, payload: {'transitionType': 'repeat'}),
      makeResponse(key: 't3', order: 2, isCorrect: true, isMissed: false, rtMs: 1200, payload: {'transitionType': 'repeat'}),
      makeResponse(key: 't4', order: 3, isCorrect: true, isMissed: false, rtMs: 1600, payload: {'transitionType': 'switch'}),
      makeResponse(key: 't5', order: 4, isCorrect: true, isMissed: false, rtMs: 1800, payload: {'transitionType': 'switch'}),
      makeResponse(key: 't6', order: 5, isCorrect: false, isMissed: false, rtMs: 2000, payload: {'transitionType': 'switch'}),
    ];
    final f1 = FeatureExtractor.extract(
      activityCode: ActivityCodes.executiveCueSwitch,
      activityVersion: 1,
      totalScheduledTrials: 6,
      responses: fullResponses,
      completionTimeMs: 8500,
    );
    expect(f1.explanationMap['repeatTrialCount'], 2);
    expect(f1.explanationMap['switchTrialCount'], 3);
    expect(f1.explanationMap['repeatMeanRtMs'], 1100.0);
    expect(f1.explanationMap['switchMeanRtMs'], 1700.0);
    expect(f1.explanationMap['exploratorySwitchCostRtMs'], 600.0);
    expect(f1.explanationMap['switchErrorCount'], 1);

    // Only 1 valid correct switch trial -> exploratorySwitchCostRtMs must be null.
    final sparseSwitch = fullResponses.take(4).toList();
    final f2 = FeatureExtractor.extract(
      activityCode: ActivityCodes.executiveCueSwitch,
      activityVersion: 1,
      totalScheduledTrials: 4,
      responses: sparseSwitch,
      completionTimeMs: 4700,
    );
    expect(f2.explanationMap['exploratorySwitchCostRtMs'], isNull);
  });

  test('E2 & V1 & V2 extract domain-specific metrics and enforce V2 >=2 bin guard', () {
    final e2Responses = [
      makeResponse(
        key: 't1',
        order: 0,
        isCorrect: false,
        isMissed: false,
        rtMs: 4500,
        payload: {
          'ruleType': 'descending',
          'firstResponseLatencyMs': 1500,
          'positionalMatchRatio': 0.5,
          'distractorIntrusionCount': 0,
        },
      ),
      makeResponse(
        key: 't2',
        order: 1,
        isCorrect: false,
        isMissed: true,
        rtMs: 35000,
        payload: {
          'ruleType': 'filtered_ascending',
          'firstResponseLatencyMs': 2500,
          'positionalMatchRatio': 0.25,
          'distractorIntrusionCount': 1,
        },
      ),
    ];
    final e2 = FeatureExtractor.extract(
      activityCode: ActivityCodes.executiveStepSequencing,
      activityVersion: 1,
      totalScheduledTrials: 2,
      responses: e2Responses,
      completionTimeMs: 39500,
    );
    expect(e2.explanationMap['meanFirstResponseLatencyMs'], 2000.0);
    expect(e2.explanationMap['meanPositionalMatchPct'], 37.5);
    expect(e2.explanationMap['totalDistractorIntrusions'], 1);
    expect(e2.explanationMap['descendingErrorTrials'], 1);

    final v1Responses = [
      makeResponse(
        key: 't1',
        order: 0,
        isCorrect: false,
        isMissed: true,
        rtMs: 20000,
        payload: {
          'tier': 1,
          'hits': 2,
          'omissions': 1,
          'falseAlarms': 1,
          'partialPatternRatio': 2 / 3,
          'jaccardOverlap': 0.5,
        },
      ),
    ];
    final v1 = FeatureExtractor.extract(
      activityCode: ActivityCodes.visuospatialPatternMatrix,
      activityVersion: 1,
      totalScheduledTrials: 1,
      responses: v1Responses,
      completionTimeMs: 25000,
    );
    expect(v1.explanationMap['meanPartialPatternPct'], closeTo(66.67, 0.05));
    expect(v1.explanationMap['meanJaccardPct'], 50.0);
    expect(v1.explanationMap['totalFalseAlarms'], 1);

    final v2Responses = [
      makeResponse(key: 't1', order: 0, isCorrect: true, isMissed: false, rtMs: 1200, payload: {'complexityBlocks': 4, 'angularDisparityDeg': 90}),
      makeResponse(key: 't2', order: 1, isCorrect: true, isMissed: false, rtMs: 1400, payload: {'complexityBlocks': 4, 'angularDisparityDeg': 90}),
      makeResponse(key: 't3', order: 2, isCorrect: true, isMissed: false, rtMs: 2100, payload: {'complexityBlocks': 4, 'angularDisparityDeg': 180}),
      makeResponse(key: 't4', order: 3, isCorrect: false, isMissed: false, rtMs: 1800, payload: {'complexityBlocks': 4, 'angularDisparityDeg': 180, 'selectedRole': 'mirror', 'pickedMirrorError': true}),
    ];
    // Only 1 valid correct 180-deg 4-block trial -> disparity delta must stay unavailable.
    final v2Incomplete = FeatureExtractor.extract(
      activityCode: ActivityCodes.visuospatialMentalRotation,
      activityVersion: 1,
      totalScheduledTrials: 4,
      responses: v2Responses,
      completionTimeMs: 6500,
    );
    expect(v2Incomplete.explanationMap['mirrorErrorCount'], 1);
    expect(v2Incomplete.explanationMap['angleDisparityMetricsAvailable'], isFalse);
    expect(v2Incomplete.explanationMap['exploratoryDisparityDeltaMs'], isNull);

    // Add second valid correct 180-deg 4-block trial -> now available.
    final v2Complete = FeatureExtractor.extract(
      activityCode: ActivityCodes.visuospatialMentalRotation,
      activityVersion: 1,
      totalScheduledTrials: 5,
      responses: [
        ...v2Responses,
        makeResponse(key: 't5', order: 4, isCorrect: true, isMissed: false, rtMs: 2300, payload: {'complexityBlocks': 4, 'angularDisparityDeg': 180}),
      ],
      completionTimeMs: 8800,
    );
    expect(v2Complete.explanationMap['angleDisparityMetricsAvailable'], isTrue);
    expect(v2Complete.explanationMap['meanRt90DegMs'], 1300.0);
    expect(v2Complete.explanationMap['meanRt180DegMs'], 2200.0);
    expect(v2Complete.explanationMap['exploratoryDisparityDeltaMs'], 900.0);
  });

  test('recomputeFromStored reproduces stored PerformanceFeatures and AnalysisResults identically', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await ProfileRepository(db).createProfile(
      id: 'p-repro',
      displayName: 'Repro User',
      role: 'researcher',
      ageBracket: null,
      preferredLocale: 'en',
      largeTextEnabled: true,
    );
    final repo = AssessmentRepository(db);
    final plan = ExecutiveTrialGenerator.generateCueSwitchPlan(42);
    final session = await repo.createSession(
      profileId: 'p-repro',
      plan: plan,
      localeUsed: 'en',
    );
    for (final t in plan.trials) {
      await repo.recordTrialResponse(
        sessionId: session.id,
        input: TrialResponseInput(
          trialKey: t.trialKey,
          sequenceOrder: t.sequenceOrder,
          isCorrect: t.sequenceOrder.isEven,
          isMissed: false,
          responseTimeMs: 1100 + t.sequenceOrder * 50,
          payload: t.payload,
        ),
        activeElapsedMs: 15000,
      );
    }
    final stored = await repo.completeSession(
      sessionId: session.id,
      completionTimeMs: 16200,
    );
    final rawResponses = await repo.getSessionResponses(session.id);

    final recomputed = FeatureExtractor.recomputeFromStored(
      session: stored.session,
      responses: rawResponses,
    );

    expect(recomputed.correctCount, stored.features.correctCount);
    expect(recomputed.incorrectCount, stored.features.incorrectCount);
    expect(recomputed.missedCount, stored.features.missedCount);
    expect(
      recomputed.validTimedResponseCount,
      stored.features.validTimedResponseCount,
    );
    expect(recomputed.accuracyPct, stored.features.accuracyPct);
    expect(recomputed.meanRtMs, stored.features.meanRtMs);
    expect(recomputed.medianRtMs, stored.features.medianRtMs);
    expect(recomputed.rtStdMs, stored.features.rtStdMs);
    expect(recomputed.completionTimeMs, stored.features.completionTimeMs);
    expect(
      recomputed.responseConsistencyIndex,
      stored.features.responseConsistencyIndex,
    );
    expect(recomputed.summaryBand, stored.analysis.summaryBand);
    expect(recomputed.explanationJson, stored.analysis.explanationJson);
  });
}
