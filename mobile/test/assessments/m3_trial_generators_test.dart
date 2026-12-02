import 'package:flutter_test/flutter_test.dart';
import 'package:yaadasht_app/features/assessments/executive/executive_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/visuospatial/visuospatial_trial_generator.dart';

void main() {
  group('E1 executive_cue_switch generator', () {
    test('satisfies exact 12-trial balance in Template A (even seed) and Template B (odd seed)', () {
      for (final seed in [42, 43]) {
        final planA = ExecutiveTrialGenerator.generateCueSwitchPlan(seed);
        final planB = ExecutiveTrialGenerator.generateCueSwitchPlan(seed);
        expect(planA.toJsonString(), planB.toJsonString());
        expect(planA.trials.length, 12);

        final stimCounts = <String, int>{};
        final cueCounts = <String, int>{};
        final shapeExpected = <String, int>{};
        final sizeExpected = <String, int>{};
        final transitions = <String, int>{};

        String? prevSignature;
        for (var i = 0; i < planA.trials.length; i++) {
          final p = planA.trials[i].payload;
          final cue = p['activeCue'] as String;
          final shape = p['stimulusShape'] as String;
          final size = p['stimulusSize'] as String;
          final expected = p['expectedChoice'] as String;
          final trans = p['transitionType'] as String;

          final stimKey = '${size}_$shape';
          stimCounts[stimKey] = (stimCounts[stimKey] ?? 0) + 1;
          cueCounts[cue] = (cueCounts[cue] ?? 0) + 1;
          transitions[trans] = (transitions[trans] ?? 0) + 1;

          if (cue == 'shape') {
            shapeExpected[expected] = (shapeExpected[expected] ?? 0) + 1;
          } else {
            sizeExpected[expected] = (sizeExpected[expected] ?? 0) + 1;
          }

          if (i == 0) {
            expect(trans, 'baseline_first');
            expect(p['isSwitchTrial'], isNull);
          } else {
            expect(p['isSwitchTrial'], isNotNull);
          }

          final sig = '$cue:$stimKey';
          expect(sig, isNot(prevSignature));
          prevSignature = sig;
        }

        expect(stimCounts, {
          'large_circle': 3,
          'small_circle': 3,
          'large_square': 3,
          'small_square': 3,
        });
        expect(cueCounts, {'shape': 6, 'size': 6});
        expect(shapeExpected, {'circle': 3, 'square': 3});
        expect(sizeExpected, {'large': 3, 'small': 3});
        expect(transitions, {'baseline_first': 1, 'repeat': 5, 'switch': 6});
      }
    });
  });

  group('E2 executive_step_sequencing generator', () {
    test('produces exact 6 trials with valid tilePositions, distractors, and maxUniqueSelections', () {
      final planA = ExecutiveTrialGenerator.generateStepSequencingPlan(10);
      final planB = ExecutiveTrialGenerator.generateStepSequencingPlan(10);
      expect(planA.toJsonString(), planB.toJsonString());
      expect(planA.trials.length, 6);

      for (final t in planA.trials) {
        final p = t.payload;
        final positions = Map<String, dynamic>.from(p['tilePositions'] as Map);
        final distractors = List<int>.from(p['distractorIds'] as List);
        final expected = List<int>.from(p['expectedSequence'] as List);
        expect(p['maxUniqueSelections'], 4);
        expect(expected.length, 4);
        for (final id in expected) {
          expect(positions.values, contains(id));
          expect(distractors, isNot(contains(id)));
        }
        for (final d in distractors) {
          expect(positions.values, contains(d));
        }
      }
    });
  });

  group('V1 visuospatial_pattern_matrix generator', () {
    test('enforces constant 4.0s study, non-duplicate layouts, and pattern constraints', () {
      final planA = VisuospatialTrialGenerator.generatePatternMatrixPlan(88);
      final planB = VisuospatialTrialGenerator.generatePatternMatrixPlan(88);
      expect(planA.toJsonString(), planB.toJsonString());
      expect(planA.trials.length, 8);

      final seen = <String>{};
      for (final t in planA.trials) {
        final p = t.payload;
        expect(p['studyMs'], 4000);
        expect(p['retentionMs'], 1000);
        final rows = p['rows'] as int;
        final cols = p['cols'] as int;
        final count = p['targetCount'] as int;
        final cells = List<int>.from(p['targetCells'] as List);
        expect(
          VisuospatialTrialGenerator.isValidPattern(
            rows: rows,
            cols: cols,
            cells: cells,
            expectedCount: count,
            usedSignatures: seen,
          ),
          isTrue,
        );
        seen.add('${rows}x$cols:${cells.join(",")}');
      }
    });

    test('uses verified fallback on attempt-limit exhaustion and throws StateError if exhausted', () {
      final fallbackPlan =
          VisuospatialTrialGenerator.generatePatternMatrixPlan(
            1,
            forceRandomFailureForTesting: true,
          );
      expect(fallbackPlan.trials.length, 8);
      for (final t in fallbackPlan.trials) {
        expect(t.payload['usedFallbackPattern'], isTrue);
      }

      expect(
        () => VisuospatialTrialGenerator.generatePatternMatrixPlan(
          1,
          forceRandomFailureForTesting: true,
          fallbackOverride: const {1: []},
        ),
        throwsStateError,
      );
    });
  });

  group('V2 visuospatial_mental_rotation generator', () {
    test('counterbalances angles, balances 3/3/3 screen positions, and enforces rotational uniqueness', () {
      final planA = VisuospatialTrialGenerator.generateMentalRotationPlan(55);
      final planB = VisuospatialTrialGenerator.generateMentalRotationPlan(55);
      expect(planA.toJsonString(), planB.toJsonString());
      expect(planA.trials.length, 9);

      final positionCounts = <int, int>{0: 0, 1: 0, 2: 0};
      for (var block = 0; block < 3; block++) {
        final blockAngles = <int>{};
        for (var j = 0; j < 3; j++) {
          final p = planA.trials[block * 3 + j].payload;
          final angle = p['rotationAngleDeg'] as int;
          blockAngles.add(angle);
          final expectedDisparity = angle == 180 ? 180 : 90;
          expect(p['angularDisparityDeg'], expectedDisparity);

          final expectedIdx = p['expectedOptionIndex'] as int;
          positionCounts[expectedIdx] = positionCounts[expectedIdx]! + 1;

          final options = List<Map<String, dynamic>>.from(p['options'] as List);
          expect(options.length, 3);
          expect(options[expectedIdx]['role'], 'target');

          List<GridPoint> decodePts(List<dynamic> raw) =>
              raw
                  .map(
                    (e) => (
                      x: (e as Map)['x'] as int,
                      y: e['y'] as int,
                    ),
                  )
                  .toList();
          GridPoint decodePt(Map<String, dynamic> raw) =>
              (x: raw['x'] as int, y: raw['y'] as int);

          final refCoords = decodePts(p['referenceCoords'] as List);
          final refAnchor = decodePt(
            Map<String, dynamic>.from(p['referenceAnchor'] as Map),
          );
          final targetOpt = options.firstWhere((o) => o['role'] == 'target');
          final mirrorOpt = options.firstWhere((o) => o['role'] == 'mirror');
          final structOpt = options.firstWhere(
            (o) => o['role'] == 'structural',
          );

          expect(
            VisuospatialTrialGenerator.areOptionsRotationallyUnique(
              referenceCoords: refCoords,
              referenceAnchor: refAnchor,
              targetCoords: decodePts(targetOpt['coords'] as List),
              targetAnchor: decodePt(
                Map<String, dynamic>.from(targetOpt['anchor'] as Map),
              ),
              mirrorCoords: decodePts(mirrorOpt['coords'] as List),
              mirrorAnchor: decodePt(
                Map<String, dynamic>.from(mirrorOpt['anchor'] as Map),
              ),
              structuralCoords: decodePts(structOpt['coords'] as List),
              structuralAnchor: decodePt(
                Map<String, dynamic>.from(structOpt['anchor'] as Map),
              ),
            ),
            isTrue,
          );
        }
        expect(blockAngles, {90, 180, 270});
      }
      expect(positionCounts, {0: 3, 1: 3, 2: 3});
    });

    test('rejects structural distractor that is merely a rotated target', () {
      const badCatalog = [
        PolyominoSpec(
          shapeId: 'BAD4',
          blocks: 4,
          referenceCoords: [(x: 0, y: 0), (x: 0, y: 1), (x: 0, y: 2), (x: 1, y: 0)],
          referenceAnchor: (x: 0, y: 2),
          // Rotated 90 deg CW version of referenceCoords + anchor:
          structuralCoords: [(x: 0, y: 1), (x: 1, y: 1), (x: 2, y: 1), (x: 0, y: 0)],
          structuralAnchor: (x: 2, y: 1),
        ),
      ];

      expect(
        () => VisuospatialTrialGenerator.generateMentalRotationPlan(
          1,
          fourBlockOverride: badCatalog,
        ),
        throwsStateError,
      );
    });
  });
}
