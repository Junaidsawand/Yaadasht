import 'dart:convert';
import 'dart:math' as math;

import '../../core/database/app_database.dart';
import '../assessments/shared/assessment_models.dart';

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

/// Computes activity-specific exploratory descriptive metrics from stored raw payloads.
abstract final class ActivityMetricExtractor {
  static Map<String, Object?> extract({
    required String activityCode,
    required List<AssessmentResponseRecord> responses,
  }) {
    final payloads = <({AssessmentResponseRecord row, Map<String, dynamic> data})>[];
    final tierStats = <int, ({int total, int correct})>{};

    for (final r in responses) {
      if (r.responsePayloadJson == null || r.responsePayloadJson!.isEmpty) {
        continue;
      }
      try {
        final decoded = jsonDecode(r.responsePayloadJson!);
        if (decoded is Map<String, dynamic>) {
          payloads.add((row: r, data: decoded));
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

    final tierBreakdown = <String, Map<String, int>>{
      for (final entry in tierStats.entries)
        'tier_${entry.key}': {
          'total': entry.value.total,
          'correct': entry.value.correct,
        },
    };

    final specific = switch (activityCode) {
      ActivityCodes.executiveCueSwitch => _extractCueSwitch(payloads),
      ActivityCodes.executiveStepSequencing => _extractStepSequencing(payloads),
      ActivityCodes.visuospatialPatternMatrix => _extractPatternMatrix(payloads),
      ActivityCodes.visuospatialMentalRotation => _extractMentalRotation(
        payloads,
      ),
      _ => _extractDefaultPartialRecall(payloads),
    };

    return {
      if (tierBreakdown.isNotEmpty) 'tierBreakdown': tierBreakdown,
      ...specific,
    };
  }

  static Map<String, Object?> _extractDefaultPartialRecall(
    List<({AssessmentResponseRecord row, Map<String, dynamic> data})> payloads,
  ) {
    final partialRatios = <double>[];
    for (final p in payloads) {
      final ratio =
          p.data['partialRecallRatio'] ?? p.data['partialHitRatio'];
      if (ratio is num) {
        partialRatios.add(ratio.toDouble());
      }
    }
    if (partialRatios.isEmpty) return const {};
    final meanPct =
        (partialRatios.reduce((a, b) => a + b) / partialRatios.length) * 100.0;
    return {'meanPartialRecallPct': _round2(meanPct)};
  }

  static Map<String, Object?> _extractCueSwitch(
    List<({AssessmentResponseRecord row, Map<String, dynamic> data})> payloads,
  ) {
    var repeatTotal = 0;
    var repeatCorrect = 0;
    var switchTotal = 0;
    var switchCorrect = 0;
    var switchErrorCount = 0;
    final repeatRts = <double>[];
    final switchRts = <double>[];

    for (final p in payloads) {
      final transition = p.data['transitionType'];
      if (transition == 'baseline_first') continue;

      final isSwitch = transition == 'switch' || p.data['isSwitchTrial'] == true;
      final isRepeat = transition == 'repeat' || p.data['isSwitchTrial'] == false;

      if (isRepeat) {
        repeatTotal++;
        if (p.row.isCorrect) {
          repeatCorrect++;
          if (!p.row.isMissed && p.row.responseTimeMs >= 0) {
            repeatRts.add(p.row.responseTimeMs.toDouble());
          }
        }
      } else if (isSwitch) {
        switchTotal++;
        if (p.row.isCorrect) {
          switchCorrect++;
          if (!p.row.isMissed && p.row.responseTimeMs >= 0) {
            switchRts.add(p.row.responseTimeMs.toDouble());
          }
        } else {
          switchErrorCount++;
        }
      }
    }

    final repeatAcc =
        repeatTotal > 0 ? (repeatCorrect / repeatTotal) * 100.0 : null;
    final switchAcc =
        switchTotal > 0 ? (switchCorrect / switchTotal) * 100.0 : null;
    final repeatMean =
        repeatRts.isNotEmpty
            ? repeatRts.reduce((a, b) => a + b) / repeatRts.length
            : null;
    final switchMean =
        switchRts.isNotEmpty
            ? switchRts.reduce((a, b) => a + b) / switchRts.length
            : null;
    final double? switchCost =
        (repeatRts.length >= 2 &&
                switchRts.length >= 2 &&
                repeatMean != null &&
                switchMean != null)
            ? switchMean - repeatMean
            : null;

    return {
      'repeatTrialCount': repeatTotal,
      'switchTrialCount': switchTotal,
      'repeatValidCorrectRtCount': repeatRts.length,
      'switchValidCorrectRtCount': switchRts.length,
      if (repeatAcc != null) 'repeatAccuracyPct': _round2(repeatAcc),
      if (switchAcc != null) 'switchAccuracyPct': _round2(switchAcc),
      if (repeatMean != null) 'repeatMeanRtMs': _round1(repeatMean),
      if (switchMean != null) 'switchMeanRtMs': _round1(switchMean),
      'exploratorySwitchCostRtMs':
          switchCost != null ? _round1(switchCost) : null,
      'switchErrorCount': switchErrorCount,
    };
  }

  static Map<String, Object?> _extractStepSequencing(
    List<({AssessmentResponseRecord row, Map<String, dynamic> data})> payloads,
  ) {
    final firstLatencies = <double>[];
    final positionalRatios = <double>[];
    var totalDistractorIntrusions = 0;
    var descendingErrorTrials = 0;

    for (final p in payloads) {
      final firstLat = p.data['firstResponseLatencyMs'];
      if (firstLat is num) {
        firstLatencies.add(firstLat.toDouble());
      }
      final ratio = p.data['positionalMatchRatio'];
      if (ratio is num) {
        positionalRatios.add(ratio.toDouble());
      }
      final intrusions = p.data['distractorIntrusionCount'];
      if (intrusions is int) {
        totalDistractorIntrusions += intrusions;
      }
      if (p.data['ruleType'] == 'descending' && !p.row.isCorrect) {
        descendingErrorTrials++;
      }
    }

    final meanFirstLat =
        firstLatencies.isNotEmpty
            ? firstLatencies.reduce((a, b) => a + b) / firstLatencies.length
            : null;
    final meanPosPct =
        positionalRatios.isNotEmpty
            ? (positionalRatios.reduce((a, b) => a + b) /
                    positionalRatios.length) *
                100.0
            : null;

    return {
      'meanFirstResponseLatencyMs':
          meanFirstLat != null ? _round1(meanFirstLat) : null,
      if (meanPosPct != null) 'meanPositionalMatchPct': _round2(meanPosPct),
      'totalDistractorIntrusions': totalDistractorIntrusions,
      'descendingErrorTrials': descendingErrorTrials,
      'exploratoryPrototypeNotice': true,
    };
  }

  static Map<String, Object?> _extractPatternMatrix(
    List<({AssessmentResponseRecord row, Map<String, dynamic> data})> payloads,
  ) {
    final partialRatios = <double>[];
    final jaccardScores = <double>[];
    var totalHits = 0;
    var totalOmissions = 0;
    var totalFalseAlarms = 0;

    for (final p in payloads) {
      final pr = p.data['partialPatternRatio'];
      if (pr is num) partialRatios.add(pr.toDouble());
      final jc = p.data['jaccardOverlap'];
      if (jc is num) jaccardScores.add(jc.toDouble());
      if (p.data['hits'] is int) totalHits += p.data['hits'] as int;
      if (p.data['omissions'] is int) {
        totalOmissions += p.data['omissions'] as int;
      }
      if (p.data['falseAlarms'] is int) {
        totalFalseAlarms += p.data['falseAlarms'] as int;
      }
    }

    final meanPartialPct =
        partialRatios.isNotEmpty
            ? (partialRatios.reduce((a, b) => a + b) / partialRatios.length) *
                100.0
            : null;
    final meanJaccardPct =
        jaccardScores.isNotEmpty
            ? (jaccardScores.reduce((a, b) => a + b) / jaccardScores.length) *
                100.0
            : null;

    return {
      if (meanPartialPct != null)
        'meanPartialPatternPct': _round2(meanPartialPct),
      if (meanJaccardPct != null) 'meanJaccardPct': _round2(meanJaccardPct),
      'totalHits': totalHits,
      'totalOmissions': totalOmissions,
      'totalFalseAlarms': totalFalseAlarms,
    };
  }

  static Map<String, Object?> _extractMentalRotation(
    List<({AssessmentResponseRecord row, Map<String, dynamic> data})> payloads,
  ) {
    var mirrorErrors = 0;
    var structuralErrors = 0;
    final rt90FourBlock = <double>[];
    final rt180FourBlock = <double>[];

    for (final p in payloads) {
      if (!p.row.isCorrect && !p.row.isMissed) {
        if (p.data['pickedMirrorError'] == true ||
            p.data['selectedRole'] == 'mirror') {
          mirrorErrors++;
        } else if (p.data['selectedRole'] == 'structural') {
          structuralErrors++;
        }
      }

      // Compute disparity RT strictly within comparable 4-block valid correct trials.
      final blocks = p.data['complexityBlocks'];
      final disparity = p.data['angularDisparityDeg'];
      if (blocks == 4 &&
          p.row.isCorrect &&
          !p.row.isMissed &&
          p.row.responseTimeMs >= 0) {
        if (disparity == 90) {
          rt90FourBlock.add(p.row.responseTimeMs.toDouble());
        } else if (disparity == 180) {
          rt180FourBlock.add(p.row.responseTimeMs.toDouble());
        }
      }
    }

    final available = rt90FourBlock.length >= 2 && rt180FourBlock.length >= 2;
    final mean90 =
        available
            ? rt90FourBlock.reduce((a, b) => a + b) / rt90FourBlock.length
            : null;
    final mean180 =
        available
            ? rt180FourBlock.reduce((a, b) => a + b) / rt180FourBlock.length
            : null;
    final delta = (available && mean90 != null && mean180 != null)
        ? mean180 - mean90
        : null;

    return {
      'mirrorErrorCount': mirrorErrors,
      'structuralErrorCount': structuralErrors,
      'angleDisparityMetricsAvailable': available,
      'validCorrect90Count': rt90FourBlock.length,
      'validCorrect180Count': rt180FourBlock.length,
      'meanRt90DegMs': mean90 != null ? _round1(mean90) : null,
      'meanRt180DegMs': mean180 != null ? _round1(mean180) : null,
      'exploratoryDisparityDeltaMs': delta != null ? _round1(delta) : null,
    };
  }

  static double _round1(double v) => double.parse(v.toStringAsFixed(1));
  static double _round2(double v) => double.parse(v.toStringAsFixed(2));
}

/// Computes descriptive, activity-specific behavioral metrics without clinical thresholds.
abstract final class FeatureExtractor {
  static const String engineVersion = 'descriptive_m2_v1';

  /// Deterministic re-analysis from persisted session + response records.
  static ExtractedFeatures recomputeFromStored({
    required AssessmentSessionRecord session,
    required List<AssessmentResponseRecord> responses,
  }) {
    final totalTrials =
        session.sessionPlanJson != null
            ? SessionPlan.fromJsonString(session.sessionPlanJson!).trials.length
            : responses.length;
    final completionTimeMs = session.totalDurationMs ?? session.activeElapsedMs;

    return extract(
      activityCode: session.activityCode,
      activityVersion: session.activityVersion,
      totalScheduledTrials: totalTrials,
      responses: responses,
      completionTimeMs: completionTimeMs,
    );
  }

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
    }

    final validCount = validRts.length;
    final implicitMissed = math.max(
      0,
      n - (correctCount + incorrectCount + missedCount),
    );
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

    final activitySpecific = ActivityMetricExtractor.extract(
      activityCode: activityCode,
      responses: responses,
    );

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
        ...activitySpecific,
        'nonDiagnosticNotice': true,
      },
    );
  }
}
