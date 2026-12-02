import 'package:flutter_test/flutter_test.dart';
import 'package:yaadasht_app/features/assessments/attention/attention_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/memory/memory_trial_generator.dart';

void main() {
  test('Memory Object Recall plan is deterministic with 3/3/2 tiers', () {
    final a = MemoryTrialGenerator.generateObjectRecallPlan(42);
    final b = MemoryTrialGenerator.generateObjectRecallPlan(42);

    expect(a.toJsonString(), b.toJsonString());
    expect(a.trials.length, 8);
    expect(a.trials.where((t) => t.tier == 1).length, 3);
    expect(a.trials.where((t) => t.tier == 2).length, 3);
    expect(a.trials.where((t) => t.tier == 3).length, 2);

    for (final trial in a.trials) {
      final targets = List<String>.from(trial.payload['targetIds'] as List);
      final options = List<String>.from(trial.payload['optionIds'] as List);
      expect(options.length, targets.length * 2);
      expect(options.toSet().length, options.length);
      for (final target in targets) {
        expect(options, contains(target));
      }
    }
  });

  test('Memory Pair Match avoids repeating (object, slot) pairs across trials', () {
    final planA = MemoryTrialGenerator.generatePairMatchPlan(101);
    final planB = MemoryTrialGenerator.generatePairMatchPlan(101);

    expect(planA.toJsonString(), planB.toJsonString());
    expect(planA.trials.length, 6);

    final seenPairs = <String>{};
    for (final trial in planA.trials) {
      final assignments = Map<String, dynamic>.from(
        trial.payload['slotAssignments'] as Map,
      );
      final targetObjectId = trial.payload['targetObjectId'] as String;
      final targetSlot = trial.payload['targetSlotIndex'] as int;
      expect(assignments[targetSlot.toString()], targetObjectId);

      for (final entry in assignments.entries) {
        final pairKey = '${entry.value}@${entry.key}';
        expect(
          seenPairs.contains(pairKey),
          isFalse,
          reason: 'Repeated pair $pairKey found in trial ${trial.trialKey}',
        );
        seenPairs.add(pairKey);
      }
    }
  });

  test('Attention Target Scan balances quadrants and randomizes distractors', () {
    final planA = AttentionTrialGenerator.generateTargetScanPlan(77);
    final planB = AttentionTrialGenerator.generateTargetScanPlan(77);

    expect(planA.toJsonString(), planB.toJsonString());
    expect(planA.trials.length, 10);

    final coveredQuadrants = <int>{};
    for (final trial in planA.trials) {
      final rows = trial.payload['rows'] as int;
      final cols = trial.payload['cols'] as int;
      final targetId = trial.payload['targetSymbolId'] as String;
      final targetIndices = List<int>.from(
        trial.payload['targetIndices'] as List,
      );
      final cells = List<String>.from(trial.payload['cells'] as List);

      expect(cells.length, rows * cols);
      for (var idx = 0; idx < cells.length; idx++) {
        if (targetIndices.contains(idx)) {
          expect(cells[idx], targetId);
          final r = idx ~/ cols;
          final c = idx % cols;
          final q = (r >= (rows / 2).floor() ? 2 : 0) +
              (c >= (cols / 2).floor() ? 1 : 0);
          coveredQuadrants.add(q);
        } else {
          expect(cells[idx], isNot(targetId));
        }
      }
    }

    expect(coveredQuadrants, {0, 1, 2, 3});
  });

  test('Attention Rule Discrimination balances 6 Match and 6 Different trials', () {
    final planA = AttentionTrialGenerator.generateRuleDiscriminationPlan(999);
    final planB = AttentionTrialGenerator.generateRuleDiscriminationPlan(999);

    expect(planA.toJsonString(), planB.toJsonString());
    expect(planA.trials.length, 12);

    var totalMatch = 0;
    var totalDifferent = 0;

    for (var tier = 1; tier <= 3; tier++) {
      final tierTrials = planA.trials.where((t) => t.tier == tier).toList();
      expect(tierTrials.length, 4);
      final tierMatch =
          tierTrials.where((t) => t.payload['expectedMatch'] == true).length;
      final tierDiff =
          tierTrials.where((t) => t.payload['expectedMatch'] == false).length;
      expect(tierMatch, 2);
      expect(tierDiff, 2);
      totalMatch += tierMatch;
      totalDifferent += tierDiff;
    }

    expect(totalMatch, 6);
    expect(totalDifferent, 6);
  });
}
