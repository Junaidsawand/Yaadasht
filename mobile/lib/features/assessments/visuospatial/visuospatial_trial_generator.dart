import 'dart:math';

import '../shared/assessment_models.dart';

/// Integer 2D grid coordinate for polyomino mental rotation shapes.
typedef GridPoint = ({int x, int y});

/// Catalog entry for an asymmetric chiral polyomino and its structural distractor.
class PolyominoSpec {
  const PolyominoSpec({
    required this.shapeId,
    required this.blocks,
    required this.referenceCoords,
    required this.referenceAnchor,
    required this.structuralCoords,
    required this.structuralAnchor,
  });

  final String shapeId;
  final int blocks;
  final List<GridPoint> referenceCoords;
  final GridPoint referenceAnchor;
  final List<GridPoint> structuralCoords;
  final GridPoint structuralAnchor;
}

/// Deterministic trial generator for Visuospatial Ability prototype activities.
abstract final class VisuospatialTrialGenerator {
  static const int patternMatrixVersion = 1;
  static const int mentalRotationVersion = 1;
  static const int maxPatternGenerationAttempts = 200;
  static const int maxRotationGenerationAttempts = 100;

  /// Pre-verified fallback patterns per tier (checked by isValidPattern at runtime & tests).
  static const Map<int, List<List<int>>> kFallbackPatterns = {
    1: [
      [0, 5, 7],
      [1, 3, 8],
      [1, 5, 6],
    ],
    2: [
      [0, 3, 5, 10],
      [1, 4, 7, 9],
      [2, 5, 8, 11],
    ],
    3: [
      [0, 3, 5, 10, 15],
      [1, 6, 8, 13, 14],
    ],
  };

  /// Validates V1 spatial constraints: >=2 rows, >=2 cols, upper+lower half coverage,
  /// non-linear (not a single row/col/diagonal), bounded adjacency, and session uniqueness.
  static bool isValidPattern({
    required int rows,
    required int cols,
    required List<int> cells,
    required int expectedCount,
    required Set<String> usedSignatures,
  }) {
    if (cells.length != expectedCount) return false;
    final unique = cells.toSet();
    if (unique.length != expectedCount) return false;
    if (cells.any((idx) => idx < 0 || idx >= rows * cols)) return false;

    final rowSet = <int>{};
    final colSet = <int>{};
    var hasUpper = false;
    var hasLower = false;
    final upperCutoff = rows ~/ 2;
    final lowerStart = (rows / 2).ceil();

    final coords = <({int r, int c})>[];
    for (final idx in cells) {
      final r = idx ~/ cols;
      final c = idx % cols;
      rowSet.add(r);
      colSet.add(c);
      if (r < upperCutoff) hasUpper = true;
      if (r >= lowerStart || (rows.isOdd && r >= upperCutoff)) hasLower = true;
      coords.add((r: r, c: c));
    }

    if (rowSet.length < 2 || colSet.length < 2) return false;
    if (!hasUpper || !hasLower) return false;

    // Reject straight diagonals (r == c or r + c == cols - 1 across all cells).
    final onMainDiag = coords.every((p) => p.r == p.c);
    final onAntiDiag = coords.every((p) => p.r + p.c == cols - 1);
    if (onMainDiag || onAntiDiag) return false;

    // Bounded orthogonal adjacency prevents tight 2x2/cross clumps.
    final maxNeighbors = expectedCount <= 4 ? 2 : 3;
    for (final a in coords) {
      var neighbors = 0;
      for (final b in coords) {
        if ((a.r - b.r).abs() + (a.c - b.c).abs() == 1) {
          neighbors++;
        }
      }
      if (neighbors > maxNeighbors) return false;
    }

    final sorted = List<int>.from(cells)..sort();
    final sig = '${rows}x$cols:${sorted.join(",")}';
    return !usedSignatures.contains(sig);
  }

  /// Generates 8 Grid Pattern Matrix Recall trials with constant 4.0s study exposure.
  static SessionPlan generatePatternMatrixPlan(
    int seed, {
    int maxGenerationAttempts = maxPatternGenerationAttempts,
    Map<int, List<List<int>>>? fallbackOverride,
    bool forceRandomFailureForTesting = false,
  }) {
    final rng = Random(seed);
    final trials = <PlannedTrial>[];
    final usedSignatures = <String>{};
    final fallbacks = fallbackOverride ?? kFallbackPatterns;

    // Unequal 3/3/2 tier split limits Tier 3 fatigue; exposure held constant at 4000ms.
    const specs = [
      (tier: 1, rows: 3, cols: 3, targets: 3, windowMs: 20000),
      (tier: 1, rows: 3, cols: 3, targets: 3, windowMs: 20000),
      (tier: 1, rows: 3, cols: 3, targets: 3, windowMs: 20000),
      (tier: 2, rows: 3, cols: 4, targets: 4, windowMs: 25000),
      (tier: 2, rows: 3, cols: 4, targets: 4, windowMs: 25000),
      (tier: 2, rows: 3, cols: 4, targets: 4, windowMs: 25000),
      (tier: 3, rows: 4, cols: 4, targets: 5, windowMs: 25000),
      (tier: 3, rows: 4, cols: 4, targets: 5, windowMs: 25000),
    ];

    for (var i = 0; i < specs.length; i++) {
      final spec = specs[i];
      final totalCells = spec.rows * spec.cols;
      List<int>? chosen;
      var usedFallback = false;

      if (!forceRandomFailureForTesting) {
        for (var attempt = 0; attempt < maxGenerationAttempts; attempt++) {
          final pool = List<int>.generate(totalCells, (x) => x)..shuffle(rng);
          final candidate = pool.take(spec.targets).toList()..sort();
          if (isValidPattern(
            rows: spec.rows,
            cols: spec.cols,
            cells: candidate,
            expectedCount: spec.targets,
            usedSignatures: usedSignatures,
          )) {
            chosen = candidate;
            break;
          }
        }
      }

      if (chosen == null) {
        final candidates = fallbacks[spec.tier] ?? const <List<int>>[];
        for (final fb in candidates) {
          final sortedFb = List<int>.from(fb)..sort();
          if (isValidPattern(
            rows: spec.rows,
            cols: spec.cols,
            cells: sortedFb,
            expectedCount: spec.targets,
            usedSignatures: usedSignatures,
          )) {
            chosen = sortedFb;
            usedFallback = true;
            break;
          }
        }
      }

      if (chosen == null) {
        throw StateError(
          'V1 pattern generation failed after $maxGenerationAttempts attempts '
          'for trial ${i + 1} (tier ${spec.tier}).',
        );
      }

      usedSignatures.add('${spec.rows}x${spec.cols}:${chosen.join(",")}');

      trials.add(
        PlannedTrial(
          trialKey: 'vis_matrix_v${patternMatrixVersion}_t${i + 1}',
          sequenceOrder: i,
          tier: spec.tier,
          responseWindowMs: spec.windowMs,
          payload: {
            'tier': spec.tier,
            'rows': spec.rows,
            'cols': spec.cols,
            'targetCount': spec.targets,
            'targetCells': chosen,
            'studyMs': 4000,
            'retentionMs': 1000,
            'usedFallbackPattern': usedFallback,
          },
        ),
      );
    }

    return SessionPlan(
      activityCode: ActivityCodes.visuospatialPatternMatrix,
      activityVersion: patternMatrixVersion,
      trialSeed: seed,
      trials: trials,
    );
  }

  // --- V2: 2D Polyomino Mental Rotation & Mirror Discrimination ---

  static const List<PolyominoSpec> kFourBlockCatalog = [
    PolyominoSpec(
      shapeId: 'L4',
      blocks: 4,
      referenceCoords: [(x: 0, y: 0), (x: 0, y: 1), (x: 0, y: 2), (x: 1, y: 0)],
      referenceAnchor: (x: 0, y: 2),
      structuralCoords: [(x: 0, y: 0), (x: 0, y: 1), (x: 1, y: 1), (x: 2, y: 1)],
      structuralAnchor: (x: 0, y: 0),
    ),
    PolyominoSpec(
      shapeId: 'J4',
      blocks: 4,
      referenceCoords: [(x: 1, y: 0), (x: 1, y: 1), (x: 1, y: 2), (x: 0, y: 0)],
      referenceAnchor: (x: 1, y: 2),
      structuralCoords: [(x: 0, y: 0), (x: 1, y: 0), (x: 1, y: 1), (x: 2, y: 1)],
      structuralAnchor: (x: 0, y: 0),
    ),
  ];

  static const List<PolyominoSpec> kFiveBlockCatalog = [
    PolyominoSpec(
      shapeId: 'F5',
      blocks: 5,
      referenceCoords: [
        (x: 1, y: 0),
        (x: 1, y: 1),
        (x: 1, y: 2),
        (x: 2, y: 2),
        (x: 0, y: 1),
      ],
      referenceAnchor: (x: 1, y: 0),
      structuralCoords: [
        (x: 0, y: 0),
        (x: 0, y: 1),
        (x: 0, y: 2),
        (x: 1, y: 2),
        (x: 2, y: 2),
      ],
      structuralAnchor: (x: 0, y: 0),
    ),
    PolyominoSpec(
      shapeId: 'P5',
      blocks: 5,
      referenceCoords: [
        (x: 0, y: 0),
        (x: 0, y: 1),
        (x: 0, y: 2),
        (x: 1, y: 1),
        (x: 1, y: 2),
      ],
      referenceAnchor: (x: 0, y: 0),
      structuralCoords: [
        (x: 0, y: 0),
        (x: 1, y: 0),
        (x: 1, y: 1),
        (x: 1, y: 2),
        (x: 2, y: 2),
      ],
      structuralAnchor: (x: 0, y: 0),
    ),
    PolyominoSpec(
      shapeId: 'N5',
      blocks: 5,
      referenceCoords: [
        (x: 0, y: 0),
        (x: 0, y: 1),
        (x: 1, y: 1),
        (x: 1, y: 2),
        (x: 1, y: 3),
      ],
      referenceAnchor: (x: 0, y: 0),
      structuralCoords: [
        (x: 0, y: 0),
        (x: 1, y: 0),
        (x: 2, y: 0),
        (x: 2, y: 1),
        (x: 2, y: 2),
      ],
      structuralAnchor: (x: 0, y: 0),
    ),
  ];

  static GridPoint _rotatePointCW(GridPoint p, int steps90) {
    var x = p.x;
    var y = p.y;
    for (var s = 0; s < (steps90 % 4); s++) {
      final nx = y;
      final ny = -x;
      x = nx;
      y = ny;
    }
    return (x: x, y: y);
  }

  static GridPoint _mirrorPointX(GridPoint p) => (x: -p.x, y: p.y);

  /// Rotates clockwise by [angleDeg] and optionally mirrors coordinates around X, then normalizes to (0, 0).
  static ({List<GridPoint> coords, GridPoint anchor}) transformCoords({
    required List<GridPoint> coords,
    required GridPoint anchor,
    required int angleDeg,
    required bool mirrored,
  }) {
    final steps90 = (angleDeg ~/ 90) % 4;
    final transformed =
        coords
            .map(
              (p) => _rotatePointCW(mirrored ? _mirrorPointX(p) : p, steps90),
            )
            .toList();
    final transformedAnchor = _rotatePointCW(
      mirrored ? _mirrorPointX(anchor) : anchor,
      steps90,
    );
    return normalizeGeometry(transformed, transformedAnchor);
  }

  /// Translates coords and anchor to origin (0, 0) and sorts coords deterministically.
  static ({List<GridPoint> coords, GridPoint anchor}) normalizeGeometry(
    List<GridPoint> coords,
    GridPoint anchor,
  ) {
    var minX = coords.first.x;
    var minY = coords.first.y;
    for (final p in coords) {
      if (p.x < minX) minX = p.x;
      if (p.y < minY) minY = p.y;
    }
    final normalized =
        coords.map((p) => (x: p.x - minX, y: p.y - minY)).toList()..sort((a, b) {
          final cmpX = a.x.compareTo(b.x);
          return cmpX != 0 ? cmpX : a.y.compareTo(b.y);
        });
    final normAnchor = (x: anchor.x - minX, y: anchor.y - minY);
    return (coords: normalized, anchor: normAnchor);
  }

  static String normalizedSignature(List<GridPoint> coords, GridPoint anchor) {
    final norm = normalizeGeometry(coords, anchor);
    final coordsStr = norm.coords.map((p) => '${p.x},${p.y}').join(';');
    return '$coordsStr|${norm.anchor.x},${norm.anchor.y}';
  }

  /// Canonical rotation-invariant key across all 4 planar 90-degree rotations.
  static String rotationInvariantKey(List<GridPoint> coords, GridPoint anchor) {
    final keys = <String>[];
    for (var k = 0; k < 4; k++) {
      final rc = coords.map((p) => _rotatePointCW(p, k)).toList();
      final ra = _rotatePointCW(anchor, k);
      keys.add(normalizedSignature(rc, ra));
    }
    keys.sort();
    return keys.first;
  }

  /// Validates rotational uniqueness of target, mirror, and structural options.
  static bool areOptionsRotationallyUnique({
    required List<GridPoint> referenceCoords,
    required GridPoint referenceAnchor,
    required List<GridPoint> targetCoords,
    required GridPoint targetAnchor,
    required List<GridPoint> mirrorCoords,
    required GridPoint mirrorAnchor,
    required List<GridPoint> structuralCoords,
    required GridPoint structuralAnchor,
  }) {
    final refKey = rotationInvariantKey(referenceCoords, referenceAnchor);
    final targetKey = rotationInvariantKey(targetCoords, targetAnchor);
    final mirrorKey = rotationInvariantKey(mirrorCoords, mirrorAnchor);
    final structuralKey = rotationInvariantKey(
      structuralCoords,
      structuralAnchor,
    );

    if (targetKey != refKey) return false;
    if (mirrorKey == refKey) return false;
    if (structuralKey == refKey || structuralKey == mirrorKey) return false;

    final targetSig = normalizedSignature(targetCoords, targetAnchor);
    final mirrorSig = normalizedSignature(mirrorCoords, mirrorAnchor);
    final structuralSig = normalizedSignature(
      structuralCoords,
      structuralAnchor,
    );
    return targetSig != mirrorSig &&
        targetSig != structuralSig &&
        mirrorSig != structuralSig;
  }

  static List<Map<String, int>> _encodePoints(List<GridPoint> pts) =>
      pts.map((p) => {'x': p.x, 'y': p.y}).toList();

  /// Generates 9 Mental Rotation trials with 3 balanced choices and counterbalanced angles.
  static SessionPlan generateMentalRotationPlan(
    int seed, {
    List<PolyominoSpec>? fourBlockOverride,
    List<PolyominoSpec>? fiveBlockOverride,
    int maxAttempts = maxRotationGenerationAttempts,
  }) {
    final rng = Random(seed);
    final fourCatalog = fourBlockOverride ?? kFourBlockCatalog;
    final fiveCatalog = fiveBlockOverride ?? kFiveBlockCatalog;

    // Counterbalance {90, 180, 270} within every 3-trial complexity block.
    final blockAngles = [
      [90, 180, 270]..shuffle(rng),
      [90, 180, 270]..shuffle(rng),
      [90, 180, 270]..shuffle(rng),
    ];
    final angles = [...blockAngles[0], ...blockAngles[1], ...blockAngles[2]];

    // Balance expectedOptionIndex across 0, 1, 2 (3 times each across 9 trials).
    final targetPositions = [0, 0, 0, 1, 1, 1, 2, 2, 2]..shuffle(rng);

    final trials = <PlannedTrial>[];
    for (var i = 0; i < 9; i++) {
      final tier = (i ~/ 3) + 1;
      final isFiveBlock = tier == 3;
      final catalog = isFiveBlock ? fiveCatalog : fourCatalog;
      final angleDeg = angles[i];
      final steps90 = angleDeg ~/ 90;
      final disparityDeg = angleDeg == 180 ? 180 : 90;
      final expectedIdx = targetPositions[i];

      Map<String, Object?>? builtPayload;
      for (var attempt = 0; attempt < maxAttempts; attempt++) {
        final spec = catalog[(i + attempt) % catalog.length];
        final normRef = normalizeGeometry(
          spec.referenceCoords,
          spec.referenceAnchor,
        );

        final rawTargetCoords =
            normRef.coords.map((p) => _rotatePointCW(p, steps90)).toList();
        final rawTargetAnchor = _rotatePointCW(normRef.anchor, steps90);
        final normTarget = normalizeGeometry(rawTargetCoords, rawTargetAnchor);

        final mirrorSteps = (steps90 + rng.nextInt(4)) % 4;
        final rawMirrorCoords =
            normRef.coords
                .map((p) => _rotatePointCW(_mirrorPointX(p), mirrorSteps))
                .toList();
        final rawMirrorAnchor = _rotatePointCW(
          _mirrorPointX(normRef.anchor),
          mirrorSteps,
        );
        final normMirror = normalizeGeometry(rawMirrorCoords, rawMirrorAnchor);

        final structSteps = rng.nextInt(4);
        final rawStructCoords =
            spec.structuralCoords
                .map((p) => _rotatePointCW(p, structSteps))
                .toList();
        final rawStructAnchor = _rotatePointCW(
          spec.structuralAnchor,
          structSteps,
        );
        final normStruct = normalizeGeometry(rawStructCoords, rawStructAnchor);

        if (areOptionsRotationallyUnique(
          referenceCoords: normRef.coords,
          referenceAnchor: normRef.anchor,
          targetCoords: normTarget.coords,
          targetAnchor: normTarget.anchor,
          mirrorCoords: normMirror.coords,
          mirrorAnchor: normMirror.anchor,
          structuralCoords: normStruct.coords,
          structuralAnchor: normStruct.anchor,
        )) {
          final distractors = [
            {
              'role': 'mirror',
              'angleDeg': mirrorSteps * 90,
              'coords': _encodePoints(normMirror.coords),
              'anchor': {'x': normMirror.anchor.x, 'y': normMirror.anchor.y},
            },
            {
              'role': 'structural',
              'angleDeg': structSteps * 90,
              'coords': _encodePoints(normStruct.coords),
              'anchor': {'x': normStruct.anchor.x, 'y': normStruct.anchor.y},
            },
          ]..shuffle(rng);

          final targetOption = {
            'role': 'target',
            'angleDeg': angleDeg,
            'coords': _encodePoints(normTarget.coords),
            'anchor': {'x': normTarget.anchor.x, 'y': normTarget.anchor.y},
          };

          final options = <Map<String, Object?>>[];
          var dIdx = 0;
          for (var pos = 0; pos < 3; pos++) {
            if (pos == expectedIdx) {
              options.add(targetOption);
            } else {
              options.add(distractors[dIdx++]);
            }
          }

          builtPayload = {
            'tier': tier,
            'complexityBlocks': spec.blocks,
            'shapeId': spec.shapeId,
            'rotationAngleDeg': angleDeg,
            'angularDisparityDeg': disparityDeg,
            'expectedOptionIndex': expectedIdx,
            'referenceCoords': _encodePoints(normRef.coords),
            'referenceAnchor': {'x': normRef.anchor.x, 'y': normRef.anchor.y},
            'options': options,
          };
          break;
        }
      }

      if (builtPayload == null) {
        throw StateError(
          'Failed to generate rotationally unique V2 trial ${i + 1} '
          'after $maxAttempts attempts.',
        );
      }

      trials.add(
        PlannedTrial(
          trialKey: 'vis_rot_v${mentalRotationVersion}_t${i + 1}',
          sequenceOrder: i,
          tier: tier,
          responseWindowMs: isFiveBlock ? 25000 : 22000,
          payload: builtPayload,
        ),
      );
    }

    return SessionPlan(
      activityCode: ActivityCodes.visuospatialMentalRotation,
      activityVersion: mentalRotationVersion,
      trialSeed: seed,
      trials: trials,
    );
  }
}
