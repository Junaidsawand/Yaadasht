import 'dart:math';

import '../shared/assessment_models.dart';

/// Deterministic trial generator for Memory domain prototype activities.
abstract final class MemoryTrialGenerator {
  static const int objectRecallVersion = 1;
  static const int pairMatchVersion = 1;

  /// Generates 8 Object Recall trials (3 Tier 1, 3 Tier 2, 2 Tier 3).
  static SessionPlan generateObjectRecallPlan(int seed) {
    final rng = Random(seed);
    final trials = <PlannedTrial>[];

    // Unequal 3/3/2 tier split intentionally limits Tier 3 load for older adults.
    const configs = [
      (tier: 1, targetCount: 2, gridCols: 2, studyMs: 4000, retentionMs: 1500, windowMs: 20000),
      (tier: 1, targetCount: 2, gridCols: 2, studyMs: 4000, retentionMs: 1500, windowMs: 20000),
      (tier: 1, targetCount: 2, gridCols: 2, studyMs: 4000, retentionMs: 1500, windowMs: 20000),
      (tier: 2, targetCount: 3, gridCols: 3, studyMs: 5000, retentionMs: 2000, windowMs: 25000),
      (tier: 2, targetCount: 3, gridCols: 3, studyMs: 5000, retentionMs: 2000, windowMs: 25000),
      (tier: 2, targetCount: 3, gridCols: 3, studyMs: 5000, retentionMs: 2000, windowMs: 25000),
      (tier: 3, targetCount: 4, gridCols: 4, studyMs: 6000, retentionMs: 2500, windowMs: 25000),
      (tier: 3, targetCount: 4, gridCols: 4, studyMs: 6000, retentionMs: 2500, windowMs: 25000),
    ];

    for (var i = 0; i < configs.length; i++) {
      final cfg = configs[i];
      final pool = List<EverydayObject>.from(EverydayObject.values)..shuffle(rng);
      final targets = pool.take(cfg.targetCount).map((e) => e.id).toList();
      final distractors =
          pool.skip(cfg.targetCount).take(cfg.targetCount).map((e) => e.id).toList();
      final options = [...targets, ...distractors]..shuffle(rng);

      trials.add(
        PlannedTrial(
          trialKey: 'mem_recall_v${objectRecallVersion}_t${i + 1}',
          sequenceOrder: i,
          tier: cfg.tier,
          responseWindowMs: cfg.windowMs,
          payload: {
            'tier': cfg.tier,
            'targetIds': targets,
            'optionIds': options,
            'gridCols': cfg.gridCols,
            'studyMs': cfg.studyMs,
            'retentionMs': cfg.retentionMs,
          },
        ),
      );
    }

    return SessionPlan(
      activityCode: ActivityCodes.memoryObjectRecall,
      activityVersion: objectRecallVersion,
      trialSeed: seed,
      trials: trials,
    );
  }

  /// Generates 6 Visual Pair Association trials avoiding repeated (object, slot) bindings.
  static SessionPlan generatePairMatchPlan(int seed) {
    final rng = Random(seed);
    final trials = <PlannedTrial>[];
    final usedObjectSlotPairs = <String>{};

    const configs = [
      (tier: 1, pairCount: 2, totalSlots: 4, cols: 2, studyMs: 5000, windowMs: 20000),
      (tier: 1, pairCount: 2, totalSlots: 4, cols: 2, studyMs: 5000, windowMs: 20000),
      (tier: 2, pairCount: 3, totalSlots: 4, cols: 2, studyMs: 6000, windowMs: 20000),
      (tier: 2, pairCount: 3, totalSlots: 4, cols: 2, studyMs: 6000, windowMs: 20000),
      (tier: 3, pairCount: 4, totalSlots: 6, cols: 3, studyMs: 7000, windowMs: 20000),
      (tier: 3, pairCount: 4, totalSlots: 6, cols: 3, studyMs: 7000, windowMs: 20000),
    ];

    for (var i = 0; i < configs.length; i++) {
      final cfg = configs[i];
      Map<int, String>? chosenAssignments;
      String? targetObjectId;
      int? targetSlotIndex;

      // Resample until no (objectId, slotIndex) pair repeats from earlier trials.
      for (var attempt = 0; attempt < 200; attempt++) {
        final objects = List<EverydayObject>.from(EverydayObject.values)
          ..shuffle(rng);
        final slots = List<int>.generate(cfg.totalSlots, (idx) => idx)
          ..shuffle(rng);

        final candidateMap = <int, String>{};
        var conflict = false;
        for (var p = 0; p < cfg.pairCount; p++) {
          final objId = objects[p].id;
          final slotIdx = slots[p];
          final key = '$objId@$slotIdx';
          if (usedObjectSlotPairs.contains(key)) {
            conflict = true;
            break;
          }
          candidateMap[slotIdx] = objId;
        }

        if (!conflict) {
          chosenAssignments = candidateMap;
          final occupiedSlots = candidateMap.keys.toList()..shuffle(rng);
          targetSlotIndex = occupiedSlots.first;
          targetObjectId = candidateMap[targetSlotIndex]!;
          for (final entry in candidateMap.entries) {
            usedObjectSlotPairs.add('${entry.value}@${entry.key}');
          }
          break;
        }
      }

      // Deterministic fallback guaranteeing at least the target binding is unique.
      if (chosenAssignments == null ||
          targetObjectId == null ||
          targetSlotIndex == null) {
        final objects = List<EverydayObject>.from(EverydayObject.values)
          ..shuffle(rng);
        final slots = List<int>.generate(cfg.totalSlots, (idx) => idx)
          ..shuffle(rng);
        chosenAssignments = <int, String>{
          for (var p = 0; p < cfg.pairCount; p++) slots[p]: objects[p].id,
        };
        targetSlotIndex = slots.first;
        targetObjectId = chosenAssignments[targetSlotIndex]!;
      }

      final serializedAssignments = <String, String>{
        for (final entry in chosenAssignments.entries)
          entry.key.toString(): entry.value,
      };

      trials.add(
        PlannedTrial(
          trialKey: 'mem_pair_v${pairMatchVersion}_t${i + 1}',
          sequenceOrder: i,
          tier: cfg.tier,
          responseWindowMs: cfg.windowMs,
          payload: {
            'tier': cfg.tier,
            'totalSlots': cfg.totalSlots,
            'cols': cfg.cols,
            'studyMs': cfg.studyMs,
            'slotAssignments': serializedAssignments,
            'targetObjectId': targetObjectId,
            'targetSlotIndex': targetSlotIndex,
            'trialSeed': seed + i,
            'activityVersion': pairMatchVersion,
          },
        ),
      );
    }

    return SessionPlan(
      activityCode: ActivityCodes.memoryPairMatch,
      activityVersion: pairMatchVersion,
      trialSeed: seed,
      trials: trials,
    );
  }
}
