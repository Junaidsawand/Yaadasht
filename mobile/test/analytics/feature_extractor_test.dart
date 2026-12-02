import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/features/analytics/feature_extractor.dart';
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
}
