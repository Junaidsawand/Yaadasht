import 'dart:math';

import '../shared/assessment_models.dart';

/// Deterministic trial generator for Attention domain prototype activities.
abstract final class AttentionTrialGenerator {
  static const int targetScanVersion = 1;
  static const int ruleDiscriminationVersion = 1;

  /// Generates 10 Selective Target Identification trials (4 Tier 1, 3 Tier 2, 3 Tier 3)
  /// with balanced spatial-zone target placement and randomized distractors.
  static SessionPlan generateTargetScanPlan(int seed) {
    final rng = Random(seed);
    final trials = <PlannedTrial>[];

    const configs = [
      (tier: 1, rows: 2, cols: 3, targets: 1, windowMs: 15000),
      (tier: 1, rows: 2, cols: 3, targets: 1, windowMs: 15000),
      (tier: 1, rows: 2, cols: 3, targets: 1, windowMs: 15000),
      (tier: 1, rows: 2, cols: 3, targets: 1, windowMs: 15000),
      (tier: 2, rows: 3, cols: 3, targets: 2, windowMs: 18000),
      (tier: 2, rows: 3, cols: 3, targets: 2, windowMs: 18000),
      (tier: 2, rows: 3, cols: 3, targets: 2, windowMs: 18000),
      (tier: 3, rows: 3, cols: 4, targets: 3, windowMs: 20000),
      (tier: 3, rows: 3, cols: 4, targets: 3, windowMs: 20000),
      (tier: 3, rows: 3, cols: 4, targets: 3, windowMs: 20000),
    ];

    // Partition grid into 4 spatial quadrants (top-left, top-right, bottom-left, bottom-right)
    // and cycle starting quadrant across trials for balanced target coverage.
    for (var i = 0; i < configs.length; i++) {
      final cfg = configs[i];
      final totalCells = cfg.rows * cfg.cols;

      final symbols = List<AttentionSymbol>.from(AttentionSymbol.values)
        ..shuffle(rng);
      final targetSymbol = symbols.first;
      final distractorPool = symbols.skip(1).toList();

      final quadrants = <int, List<int>>{0: [], 1: [], 2: [], 3: []};
      for (var idx = 0; idx < totalCells; idx++) {
        final r = idx ~/ cfg.cols;
        final c = idx % cfg.cols;
        final isBottom = r >= (cfg.rows / 2).floor();
        final isRight = c >= (cfg.cols / 2).floor();
        final q = (isBottom ? 2 : 0) + (isRight ? 1 : 0);
        quadrants[q]!.add(idx);
      }

      final targetIndices = <int>[];
      for (var t = 0; t < cfg.targets; t++) {
        final q = (i + t) % 4;
        final candidates =
            quadrants[q]!.where((idx) => !targetIndices.contains(idx)).toList();
        candidates.shuffle(rng);
        if (candidates.isNotEmpty) {
          targetIndices.add(candidates.first);
        } else {
          final fallback =
              List<int>.generate(totalCells, (x) => x)
                  .where((idx) => !targetIndices.contains(idx))
                  .toList()
                ..shuffle(rng);
          targetIndices.add(fallback.first);
        }
      }
      targetIndices.sort();

      final cells = List<String>.generate(totalCells, (idx) {
        if (targetIndices.contains(idx)) {
          return targetSymbol.id;
        }
        return distractorPool[rng.nextInt(distractorPool.length)].id;
      });

      trials.add(
        PlannedTrial(
          trialKey: 'att_scan_v${targetScanVersion}_t${i + 1}',
          sequenceOrder: i,
          tier: cfg.tier,
          responseWindowMs: cfg.windowMs,
          payload: {
            'tier': cfg.tier,
            'rows': cfg.rows,
            'cols': cfg.cols,
            'targetSymbolId': targetSymbol.id,
            'targetIndices': targetIndices,
            'cells': cells,
          },
        ),
      );
    }

    return SessionPlan(
      activityCode: ActivityCodes.attentionTargetScan,
      activityVersion: targetScanVersion,
      trialSeed: seed,
      trials: trials,
    );
  }

  /// Generates 12 balanced Rule-Based Symbol-Digit Discrimination trials
  /// (6 Match / 6 Different overall; 2 Match / 2 Different per tier).
  static SessionPlan generateRuleDiscriminationPlan(int seed) {
    final rng = Random(seed);
    final trials = <PlannedTrial>[];
    var seq = 0;

    for (var tier = 1; tier <= 3; tier++) {
      final tierMatches = [true, true, false, false]..shuffle(rng);
      for (final isMatch in tierMatches) {
        final Map<String, Object?> payload;
        if (tier == 1) {
          // Rule: Match if central digit == 5.
          const nonTargets = [2, 3, 7, 8];
          final digit = isMatch ? 5 : nonTargets[rng.nextInt(nonTargets.length)];
          payload = {
            'tier': 1,
            'ruleType': 'equals_five',
            'displayText': '$digit',
            'expectedMatch': isMatch,
          };
        } else if (tier == 2) {
          // Rule: Match if left and right digits are identical.
          final left = 1 + rng.nextInt(8);
          final int right;
          if (isMatch) {
            right = left;
          } else {
            final candidates = [
              if (left + 1 <= 9) left + 1,
              if (left - 1 >= 1) left - 1,
              (left + 3) % 9 + 1,
            ]..removeWhere((v) => v == left);
            right = candidates[rng.nextInt(candidates.length)];
          }
          payload = {
            'tier': 2,
            'ruleType': 'identical_pair',
            'displayText': '$left  |  $right',
            'expectedMatch': isMatch,
          };
        } else {
          // Rule: Match if second digit == first digit + 1.
          final first = 1 + rng.nextInt(8);
          final int second;
          if (isMatch) {
            second = first + 1;
          } else {
            final lures = [
              if (first - 1 >= 1) first - 1,
              if (first + 2 <= 9) first + 2,
              first,
            ]..removeWhere((v) => v == first + 1);
            second = lures[rng.nextInt(lures.length)];
          }
          payload = {
            'tier': 3,
            'ruleType': 'ascending_plus_one',
            'displayText': '$first  →  $second',
            'expectedMatch': isMatch,
          };
        }

        trials.add(
          PlannedTrial(
            trialKey: 'att_rule_v${ruleDiscriminationVersion}_t${seq + 1}',
            sequenceOrder: seq,
            tier: tier,
            responseWindowMs: 8000,
            payload: payload,
          ),
        );
        seq++;
      }
    }

    return SessionPlan(
      activityCode: ActivityCodes.attentionRuleDiscrimination,
      activityVersion: ruleDiscriminationVersion,
      trialSeed: seed,
      trials: trials,
    );
  }
}
