import 'dart:convert';
import 'dart:math' as math;

import '../../core/database/app_database.dart';

/// Pure-Dart descriptive behavioral feature vector computed from trial responses.
class ExtractedFeatures {
  const ExtractedFeatures({
    required this.totalTrials,
    required this.correctCount,
    required this.incorrectCount,
    required this.missedCount,
    required this.validTimedResponseCount,
    required this.accuracyPct,
    required this.meanRtMs,
    required this.medianRtMs,
    required this.rtStdMs,
    required this.completionTimeMs,
    required this.responseConsistencyIndex,
    required this.summaryBand,
    required this.explanationMap,
  });

  final int totalTrials;
  final int correctCount;
  final int incorrectCount;
  final int missedCount;
  final int validTimedResponseCount;
  final double accuracyPct;
  final double meanRtMs;
  final double medianRtMs;
  final double rtStdMs;
  final int completionTimeMs;
  final double responseConsistencyIndex;
  final String summaryBand;
  final Map<String, Object?> explanationMap;

  String get explanationJson => jsonEncode(explanationMap);
}

/// Computes descriptive, activity-specific behavioral metrics without clinical thresholds.
abstract final class FeatureExtractor {
  static const String engineVersion = 'descriptive_m2_v1';

  static ExtractedFeatures extract({
    required String activityCode,
    required int activityVersion,
    required int totalScheduledTrials,
    required List<AssessmentResponseRecord> responses,
    required int completionTimeMs,
  }) {
    final n = totalScheduledTrials > 0 ? totalScheduledTrials : responses.length;
    if (n <= 0) {
      return ExtractedFeatures(
        totalTrials: 0,
        correctCount: 0,
        incorrectCount: 0,
        missedCount: 0,
        validTimedResponseCount: 0,
        accuracyPct: 0.0,
        meanRtMs: 0.0,
        medianRtMs: 0.0,
        rtStdMs: 0.0,
        completionTimeMs: math.max(0, completionTimeMs),
        responseConsistencyIndex: 0.0,
        summaryBand: 'session_zero_timed_responses',
        explanationMap: {
          'activityCode': activityCode,
          'activityVersion': activityVersion,
          'totalTrials': 0,
          'correctCount': 0,
          'incorrectCount': 0,
          'missedCount': 0,
          'validTimedResponseCount': 0,
          'rtMetricsAvailable': false,
          'dispersionDefined': false,
          'nonDiagnosticNotice': true,
        },
      );
    }

    var correctCount = 0;
    var incorrectCount = 0;
    var missedCount = 0;
    final validRts = <double>[];
    final partialRatios = <double>[];
    final tierStats = <int, ({int total, int correct})>{};

    for (final r in responses) {
      if (r.isMissed) {
        missedCount++;
      } else {
        if (r.isCorrect) {
          correctCount++;
        } else {
          incorrectCount++;
        }
        if (r.responseTimeMs >= 0) {
          validRts.add(r.responseTimeMs.toDouble());
        }
      }

      if (r.responsePayloadJson != null && r.responsePayloadJson!.isNotEmpty) {
        try {
          final decoded = jsonDecode(r.responsePayloadJson!);
          if (decoded is Map<String, dynamic>) {
            final ratio = decoded['partialRecallRatio'] ?? decoded['partialHitRatio'];
            if (ratio is num) {
              partialRatios.add(ratio.toDouble());
            }
            final tier = decoded['tier'];
            if (tier is int) {
              final prev = tierStats[tier] ?? (total: 0, correct: 0);
              tierStats[tier] = (
                total: prev.total + 1,
                correct: prev.correct + (r.isCorrect ? 1 : 0),
              );
            }
          }
        } catch (_) {
          // Malformed payload JSON does not halt feature computation.
        }
      }
    }

    final validCount = validRts.length;
    final implicitMissed = math.max(0, n - (correctCount + incorrectCount + missedCount));
    missedCount += implicitMissed;
    final accuracyPct = ((correctCount / n) * 100.0).clamp(0.0, 100.0);

    double meanRt = 0.0;
    double medianRt = 0.0;
    double rtStd = 0.0;

    if (validCount >= 1) {
      final sum = validRts.fold<double>(0.0, (a, b) => a + b);
      meanRt = sum / validCount;

      final sorted = List<double>.from(validRts)..sort();
      final mid = validCount ~/ 2;
      medianRt =
          validCount.isOdd ? sorted[mid] : (sorted[mid - 1] + sorted[mid]) / 2.0;

      if (validCount >= 2) {
        var sqDiffSum = 0.0;
        for (final rt in validRts) {
          final diff = rt - meanRt;
          sqDiffSum += diff * diff;
        }
        // Population standard deviation across the session's valid timed responses.
        rtStd = math.sqrt(sqDiffSum / validCount);
      }
    }

    final completionRatio = (1.0 - (missedCount / n)).clamp(0.0, 1.0);
    final double consistencyIndex;
    if (validCount == 0) {
      consistencyIndex = 0.0;
    } else if (validCount == 1) {
      consistencyIndex = (100.0 * completionRatio).clamp(0.0, 100.0);
    } else {
      final cv = meanRt > 0.0 ? (rtStd / meanRt) : 0.0;
      final clampedCv = cv.clamp(0.0, 1.0);
      consistencyIndex =
          (100.0 * (1.0 - clampedCv) * completionRatio).clamp(0.0, 100.0);
    }

    final String summaryBand;
    if (validCount == 0) {
      summaryBand = 'session_zero_timed_responses';
    } else if (missedCount == 0) {
      summaryBand = 'session_completed_all_responded';
    } else {
      summaryBand = 'session_completed_with_timeouts';
    }

    final meanPartialRecallPct =
        partialRatios.isEmpty
            ? null
            : (partialRatios.reduce((a, b) => a + b) / partialRatios.length) *
                100.0;

    final tierBreakdown = <String, Map<String, int>>{
      for (final entry in tierStats.entries)
        'tier_${entry.key}': {
          'total': entry.value.total,
          'correct': entry.value.correct,
        },
    };

    return ExtractedFeatures(
      totalTrials: n,
      correctCount: correctCount,
      incorrectCount: incorrectCount,
      missedCount: missedCount,
      validTimedResponseCount: validCount,
      accuracyPct: accuracyPct,
      meanRtMs: meanRt,
      medianRtMs: medianRt,
      rtStdMs: rtStd,
      completionTimeMs: math.max(0, completionTimeMs),
      responseConsistencyIndex: consistencyIndex,
      summaryBand: summaryBand,
      explanationMap: {
        'activityCode': activityCode,
        'activityVersion': activityVersion,
        'totalTrials': n,
        'correctCount': correctCount,
        'incorrectCount': incorrectCount,
        'missedCount': missedCount,
        'validTimedResponseCount': validCount,
        'accuracyPct': double.parse(accuracyPct.toStringAsFixed(2)),
        'meanRtMs': double.parse(meanRt.toStringAsFixed(1)),
        'medianRtMs': double.parse(medianRt.toStringAsFixed(1)),
        'rtStdMs': double.parse(rtStd.toStringAsFixed(1)),
        'responseConsistencyIndex': double.parse(
          consistencyIndex.toStringAsFixed(2),
        ),
        'rtMetricsAvailable': validCount > 0,
        'dispersionDefined': validCount >= 2,
        if (meanPartialRecallPct != null)
          'meanPartialRecallPct': double.parse(
            meanPartialRecallPct.toStringAsFixed(2),
          ),
        if (tierBreakdown.isNotEmpty) 'tierBreakdown': tierBreakdown,
        'nonDiagnosticNotice': true,
      },
    );
  }
}
