import 'dart:math';

import '../shared/assessment_models.dart';

/// Deterministic trial generator for Executive Function prototype activities.
abstract final class ExecutiveTrialGenerator {
  static const int cueSwitchVersion = 1;
  static const int stepSequencingVersion = 1;

  /// Verified 12-trial schedule balancing 4 stimulus types (x3 each),
  /// 6 shape / 6 size cues, and 5 repeat / 6 switch transitions (t1 excluded).
  static const List<({String shape, String size})> _cueSwitchStimuli = [
    (shape: 'circle', size: 'large'), // t1
    (shape: 'circle', size: 'small'), // t2
    (shape: 'circle', size: 'large'), // t3
    (shape: 'circle', size: 'small'), // t4
    (shape: 'square', size: 'large'), // t5
    (shape: 'square', size: 'small'), // t6
    (shape: 'circle', size: 'small'), // t7
    (shape: 'square', size: 'large'), // t8
    (shape: 'circle', size: 'large'), // t9
    (shape: 'square', size: 'large'), // t10
    (shape: 'square', size: 'small'), // t11
    (shape: 'square', size: 'small'), // t12
  ];

  static const List<String> _templateACues = [
    'shape',
    'shape',
    'size',
    'size',
    'shape',
    'shape',
    'size',
    'size',
    'shape',
    'size',
    'size',
    'shape',
  ];

  /// Generates 12 Alternating Cue-Rule Classification trials.
  static SessionPlan generateCueSwitchPlan(int seed) {
    final useTemplateA = seed.isEven;
    final cues =
        useTemplateA
            ? _templateACues
            : _templateACues.map((c) => c == 'shape' ? 'size' : 'shape').toList();

    final trials = <PlannedTrial>[];
    for (var i = 0; i < 12; i++) {
      final tier = (i ~/ 4) + 1;
      final activeCue = cues[i];
      final previousCue = i == 0 ? null : cues[i - 1];
      final String transitionType;
      final bool? isSwitchTrial;
      if (i == 0) {
        transitionType = 'baseline_first';
        isSwitchTrial = null;
      } else if (activeCue == previousCue) {
        transitionType = 'repeat';
        isSwitchTrial = false;
      } else {
        transitionType = 'switch';
        isSwitchTrial = true;
      }

      final stim = _cueSwitchStimuli[i];
      final expectedChoice = activeCue == 'shape' ? stim.shape : stim.size;

      trials.add(
        PlannedTrial(
          trialKey: 'exec_switch_v${cueSwitchVersion}_t${i + 1}',
          sequenceOrder: i,
          tier: tier,
          responseWindowMs: 12000,
          payload: {
            'tier': tier,
            'template': useTemplateA ? 'A' : 'B',
            'activeCue': activeCue,
            'previousCue': previousCue,
            'transitionType': transitionType,
            'isSwitchTrial': isSwitchTrial,
            'stimulusShape': stim.shape,
            'stimulusSize': stim.size,
            'expectedChoice': expectedChoice,
          },
        ),
      );
    }

    return SessionPlan(
      activityCode: ActivityCodes.executiveCueSwitch,
      activityVersion: cueSwitchVersion,
      trialSeed: seed,
      trials: trials,
    );
  }

  /// Generates 6 Rule-Constrained Sequential Planning trials (exploratory prototype).
  static SessionPlan generateStepSequencingPlan(int seed) {
    final rng = Random(seed);
    final trials = <PlannedTrial>[];

    const specs = [
      (
        tier: 1,
        rows: 2,
        cols: 2,
        tiles: [1, 2, 3, 4],
        distractors: <int>[],
        ruleType: 'ascending',
        expected: [1, 2, 3, 4],
        windowMs: 25000,
      ),
      (
        tier: 1,
        rows: 2,
        cols: 2,
        tiles: [2, 3, 5, 6],
        distractors: <int>[],
        ruleType: 'ascending',
        expected: [2, 3, 5, 6],
        windowMs: 25000,
      ),
      (
        tier: 2,
        rows: 2,
        cols: 2,
        tiles: [1, 2, 3, 4],
        distractors: <int>[],
        ruleType: 'descending',
        expected: [4, 3, 2, 1],
        windowMs: 30000,
      ),
      (
        tier: 2,
        rows: 2,
        cols: 2,
        tiles: [2, 4, 5, 6],
        distractors: <int>[],
        ruleType: 'descending',
        expected: [6, 5, 4, 2],
        windowMs: 30000,
      ),
      (
        tier: 3,
        rows: 2,
        cols: 3,
        tiles: [1, 2, 3, 4, 5, 6],
        distractors: [2, 5],
        ruleType: 'filtered_ascending',
        expected: [1, 3, 4, 6],
        windowMs: 35000,
      ),
      (
        tier: 3,
        rows: 2,
        cols: 3,
        tiles: [1, 2, 3, 4, 5, 6],
        distractors: [3, 6],
        ruleType: 'filtered_ascending',
        expected: [1, 2, 4, 5],
        windowMs: 35000,
      ),
    ];

    for (var i = 0; i < specs.length; i++) {
      final spec = specs[i];
      final shuffledTiles = List<int>.from(spec.tiles)..shuffle(rng);
      final tilePositions = <String, int>{
        for (var slot = 0; slot < shuffledTiles.length; slot++)
          slot.toString(): shuffledTiles[slot],
      };

      trials.add(
        PlannedTrial(
          trialKey: 'exec_seq_v${stepSequencingVersion}_t${i + 1}',
          sequenceOrder: i,
          tier: spec.tier,
          responseWindowMs: spec.windowMs,
          payload: {
            'tier': spec.tier,
            'rows': spec.rows,
            'cols': spec.cols,
            'ruleType': spec.ruleType,
            'tilePositions': tilePositions,
            'distractorIds': spec.distractors,
            'expectedSequence': spec.expected,
            'maxUniqueSelections': spec.expected.length,
          },
        ),
      );
    }

    return SessionPlan(
      activityCode: ActivityCodes.executiveStepSequencing,
      activityVersion: stepSequencingVersion,
      trialSeed: seed,
      trials: trials,
    );
  }
}
