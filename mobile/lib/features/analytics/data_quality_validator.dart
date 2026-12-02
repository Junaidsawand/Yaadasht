import 'dart:collection';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;

import '../../core/database/app_database.dart';
import '../assessments/shared/assessment_models.dart';
import '../assessments/visuospatial/visuospatial_trial_generator.dart';
import 'analysis_result_model.dart';
import 'analytics_repository.dart';
import 'feature_extractor.dart';

/// Builds and validates versioned `cfg_v1` CanonicalConfigSignatures across all 8 activities.
abstract final class CanonicalConfigSignatureBuilder {
  static CanonicalConfigSignature invalid({
    required String activityCode,
    required int activityVersion,
    required int scheduledTrialCount,
    required List<String> reasons,
  }) {
    return CanonicalConfigSignature(
      configSignatureVersion: AnalyticsConstants.configSignatureVersion,
      configSignatureValid: false,
      invalidationReasons: reasons,
      activityCode: activityCode,
      activityVersion: activityVersion,
      scheduledTrialCount: scheduledTrialCount,
      normalizedTierSchedule: const [],
      structuralProfile: null,
      counterbalanceVariant: null,
      baseSignatureHash: null,
      strictSignatureHash: null,
    );
  }

  static CanonicalConfigSignature build(SessionPlan plan) {
    final reasons = <String>[];
    if (plan.trials.isEmpty) {
      reasons.add('CFG_EMPTY_TRIALS');
    }
    if (plan.activityVersion <= 0) {
      reasons.add('CFG_INVALID_ACTIVITY_VERSION');
    }
    if (reasons.isNotEmpty) {
      return invalid(
        activityCode: plan.activityCode,
        activityVersion: plan.activityVersion,
        scheduledTrialCount: plan.trials.length,
        reasons: reasons,
      );
    }

    final tierCounts = SplayTreeMap<String, int>();
    for (final trial in plan.trials) {
      if (trial.tier < 1 || trial.responseWindowMs <= 0) {
        reasons.add('CFG_INVALID_TRIAL_BOUNDS');
        break;
      }
      final k = '${trial.tier}|${trial.responseWindowMs}';
      tierCounts[k] = (tierCounts[k] ?? 0) + 1;
    }

    final normalizedTierSchedule = [
      for (final e in tierCounts.entries)
        {
          'tier': int.parse(e.key.split('|')[0]),
          'responseWindowMs': int.parse(e.key.split('|')[1]),
          'count': e.value,
        },
    ];

    final extracted = switch (plan.activityCode) {
      ActivityCodes.memoryObjectRecall => _buildMemoryObjectRecall(plan, reasons),
      ActivityCodes.memoryPairMatch => _buildMemoryPairMatch(plan, reasons),
      ActivityCodes.attentionTargetScan => _buildAttentionTargetScan(
        plan,
        reasons,
      ),
      ActivityCodes.attentionRuleDiscrimination =>
        _buildAttentionRuleDiscrimination(plan, reasons),
      ActivityCodes.executiveCueSwitch => _buildExecutiveCueSwitch(plan, reasons),
      ActivityCodes.executiveStepSequencing => _buildExecutiveStepSequencing(
        plan,
        reasons,
      ),
      ActivityCodes.visuospatialPatternMatrix =>
        _buildVisuospatialPatternMatrix(plan, reasons),
      ActivityCodes.visuospatialMentalRotation =>
        _buildVisuospatialMentalRotation(plan, reasons),
      _ => (profile: null, variant: null),
    };

    if (extracted.profile == null) {
      reasons.add('CFG_UNSUPPORTED_OR_MALFORMED_ACTIVITY');
    }

    if (reasons.isNotEmpty) {
      return invalid(
        activityCode: plan.activityCode,
        activityVersion: plan.activityVersion,
        scheduledTrialCount: plan.trials.length,
        reasons: reasons,
      );
    }

    final baseMaterial = {
      'configSignatureVersion': AnalyticsConstants.configSignatureVersion,
      'activityCode': plan.activityCode,
      'activityVersion': plan.activityVersion,
      'scheduledTrialCount': plan.trials.length,
      'normalizedTierSchedule': normalizedTierSchedule,
      'structuralProfile': extracted.profile,
    };
    final baseHash = CanonicalJsonCodec.sha256HexOfJson(baseMaterial);
    final strictMaterial = {
      ...baseMaterial,
      'counterbalanceVariant': extracted.variant,
    };
    final strictHash = CanonicalJsonCodec.sha256HexOfJson(strictMaterial);

    return CanonicalConfigSignature(
      configSignatureVersion: AnalyticsConstants.configSignatureVersion,
      configSignatureValid: true,
      invalidationReasons: const [],
      activityCode: plan.activityCode,
      activityVersion: plan.activityVersion,
      scheduledTrialCount: plan.trials.length,
      normalizedTierSchedule: normalizedTierSchedule,
      structuralProfile: extracted.profile,
      counterbalanceVariant: extracted.variant,
      baseSignatureHash: baseHash,
      strictSignatureHash: strictHash,
    );
  }

  static ({Map<String, Object?>? profile, String? variant})
  _buildMemoryObjectRecall(SessionPlan plan, List<String> reasons) {
    final tuples = <Map<String, Object?>>[];
    for (final t in plan.trials) {
      final targets = t.payload['targetIds'];
      final options = t.payload['optionIds'];
      final gridCols = t.payload['gridCols'];
      final studyMs = t.payload['studyMs'];
      final retentionMs = t.payload['retentionMs'];
      if (targets is! List ||
          options is! List ||
          gridCols is! int ||
          studyMs is! int ||
          retentionMs is! int ||
          gridCols <= 0 ||
          studyMs <= 0 ||
          retentionMs < 0 ||
          targets.isEmpty) {
        reasons.add('CFG_INVALID_M1_FIELDS');
        return (profile: null, variant: null);
      }
      final targetSet = targets.map((e) => e.toString()).toSet();
      final optionSet = options.map((e) => e.toString()).toSet();
      if (targetSet.length != targets.length ||
          optionSet.length != options.length ||
          !optionSet.containsAll(targetSet)) {
        reasons.add('CFG_INVALID_M1_SET_INVARIANT');
        return (profile: null, variant: null);
      }
      tuples.add({
        'tier': t.tier,
        'targetCount': targets.length,
        'optionCount': options.length,
        'gridCols': gridCols,
        'studyMs': studyMs,
        'retentionMs': retentionMs,
        'windowMs': t.responseWindowMs,
      });
    }
    tuples.sort((a, b) => CanonicalJsonCodec.encode(a).compareTo(CanonicalJsonCodec.encode(b)));
    return (profile: {'trials': tuples}, variant: null);
  }

  static ({Map<String, Object?>? profile, String? variant})
  _buildMemoryPairMatch(SessionPlan plan, List<String> reasons) {
    final tuples = <Map<String, Object?>>[];
    for (final t in plan.trials) {
      final totalSlots = t.payload['totalSlots'];
      final cols = t.payload['cols'];
      final studyMs = t.payload['studyMs'];
      final slotMap = t.payload['slotAssignments'];
      final targetObj = t.payload['targetObjectId'];
      final targetSlot = t.payload['targetSlotIndex'];
      if (totalSlots is! int ||
          cols is! int ||
          studyMs is! int ||
          slotMap is! Map ||
          targetObj is! String ||
          targetSlot is! int ||
          totalSlots <= 0 ||
          cols <= 0 ||
          studyMs <= 0 ||
          targetSlot < 0 ||
          targetSlot >= totalSlots) {
        reasons.add('CFG_INVALID_M2_FIELDS');
        return (profile: null, variant: null);
      }
      final mappedObj = slotMap['$targetSlot'] ?? slotMap[targetSlot];
      if (mappedObj != targetObj) {
        reasons.add('CFG_INVALID_M2_TARGET_MISMATCH');
        return (profile: null, variant: null);
      }
      for (final k in slotMap.keys) {
        final idx = k is int ? k : int.tryParse(k.toString());
        if (idx == null || idx < 0 || idx >= totalSlots) {
          reasons.add('CFG_INVALID_M2_SLOT_BOUNDS');
          return (profile: null, variant: null);
        }
      }
      tuples.add({
        'tier': t.tier,
        'pairCount': slotMap.length,
        'totalSlots': totalSlots,
        'cols': cols,
        'studyMs': studyMs,
        'windowMs': t.responseWindowMs,
      });
    }
    tuples.sort((a, b) => CanonicalJsonCodec.encode(a).compareTo(CanonicalJsonCodec.encode(b)));
    return (profile: {'trials': tuples}, variant: null);
  }

  static ({Map<String, Object?>? profile, String? variant})
  _buildAttentionTargetScan(SessionPlan plan, List<String> reasons) {
    final tuples = <Map<String, Object?>>[];
    for (final t in plan.trials) {
      final rows = t.payload['rows'];
      final cols = t.payload['cols'];
      final sym = t.payload['targetSymbolId'];
      final targetIndices = t.payload['targetIndices'];
      final cells = t.payload['cells'];
      if (rows is! int ||
          cols is! int ||
          sym is! String ||
          targetIndices is! List ||
          cells is! List ||
          rows <= 0 ||
          cols <= 0 ||
          cells.length != rows * cols) {
        reasons.add('CFG_INVALID_A1_FIELDS');
        return (profile: null, variant: null);
      }
      final idxSet = <int>{};
      for (final raw in targetIndices) {
        if (raw is! int || raw < 0 || raw >= cells.length || cells[raw] != sym) {
          reasons.add('CFG_INVALID_A1_TARGET_MISMATCH');
          return (profile: null, variant: null);
        }
        idxSet.add(raw);
      }
      final totalSymInGrid = cells.where((c) => c == sym).length;
      if (idxSet.length != targetIndices.length || totalSymInGrid != idxSet.length) {
        reasons.add('CFG_INVALID_A1_GRID_INVARIANT');
        return (profile: null, variant: null);
      }
      tuples.add({
        'tier': t.tier,
        'rows': rows,
        'cols': cols,
        'targetCount': idxSet.length,
        'distractorCount': cells.length - idxSet.length,
        'windowMs': t.responseWindowMs,
      });
    }
    tuples.sort((a, b) => CanonicalJsonCodec.encode(a).compareTo(CanonicalJsonCodec.encode(b)));
    return (profile: {'trials': tuples}, variant: null);
  }

  static ({Map<String, Object?>? profile, String? variant})
  _buildAttentionRuleDiscrimination(SessionPlan plan, List<String> reasons) {
    final allowedRules = {
      'equals_five',
      'identical_pair',
      'ascending_plus_one',
    };
    final counts = SplayTreeMap<String, int>();
    for (final t in plan.trials) {
      final rule = t.payload['ruleType'];
      final expectedMatch = t.payload['expectedMatch'];
      final display = t.payload['displayText'];
      if (rule is! String ||
          !allowedRules.contains(rule) ||
          expectedMatch is! bool ||
          display is! String ||
          display.isEmpty) {
        reasons.add('CFG_INVALID_A2_FIELDS');
        return (profile: null, variant: null);
      }
      final k = '${t.tier}|$rule|$expectedMatch|${t.responseWindowMs}';
      counts[k] = (counts[k] ?? 0) + 1;
    }
    if (plan.trials.length != 12) {
      reasons.add('CFG_INVALID_A2_TRIAL_COUNT');
      return (profile: null, variant: null);
    }
    const expectedTierRules = {
      1: 'equals_five',
      2: 'identical_pair',
      3: 'ascending_plus_one',
    };
    for (var tier = 1; tier <= 3; tier++) {
      final rule = expectedTierRules[tier]!;
      if (counts['$tier|$rule|true|8000'] != 2 ||
          counts['$tier|$rule|false|8000'] != 2) {
        reasons.add('CFG_INVALID_A2_BALANCE');
        return (profile: null, variant: null);
      }
    }
    return (profile: {'groupCounts': counts}, variant: null);
  }

  static ({Map<String, Object?>? profile, String? variant})
  _buildExecutiveCueSwitch(SessionPlan plan, List<String> reasons) {
    if (plan.trials.length != 12) {
      reasons.add('CFG_INVALID_E1_TRIAL_COUNT');
      return (profile: null, variant: null);
    }

    String? templateName;
    final cueTotals = {'shape': 0, 'size': 0};
    final stimTotals = <String, int>{};
    final transTotals = {'baseline_first': 0, 'repeat': 0, 'switch': 0};
    final transStimCounts = SplayTreeMap<String, int>();
    final transCueCounts = SplayTreeMap<String, int>();

    String? prevCue;
    for (var i = 0; i < plan.trials.length; i++) {
      final p = plan.trials[i].payload;
      final tpl = p['template'];
      final cue = p['activeCue'];
      final trans = p['transitionType'];
      final shape = p['stimulusShape'];
      final size = p['stimulusSize'];
      final expected = p['expectedChoice'];
      if (tpl is! String ||
          (tpl != 'A' && tpl != 'B') ||
          cue is! String ||
          (cue != 'shape' && cue != 'size') ||
          trans is! String ||
          !transTotals.containsKey(trans) ||
          shape is! String ||
          (shape != 'circle' && shape != 'square') ||
          size is! String ||
          (size != 'large' && size != 'small') ||
          expected is! String) {
        reasons.add('CFG_INVALID_E1_FIELDS');
        return (profile: null, variant: null);
      }

      templateName ??= tpl;
      if (templateName != tpl) {
        reasons.add('CFG_INVALID_E1_MIXED_TEMPLATE');
        return (profile: null, variant: null);
      }

      final expectedCheck = cue == 'shape' ? shape : size;
      if (expected != expectedCheck) {
        reasons.add('CFG_INVALID_E1_EXPECTED_CHOICE');
        return (profile: null, variant: null);
      }

      if (i == 0) {
        if (trans != 'baseline_first') {
          reasons.add('CFG_INVALID_E1_BASELINE');
          return (profile: null, variant: null);
        }
      } else {
        final expectedTrans = cue == prevCue ? 'repeat' : 'switch';
        if (trans != expectedTrans) {
          reasons.add('CFG_INVALID_E1_TRANSITION');
          return (profile: null, variant: null);
        }
      }
      prevCue = cue;

      cueTotals[cue] = (cueTotals[cue] ?? 0) + 1;
      transTotals[trans] = (transTotals[trans] ?? 0) + 1;
      final stimKey = '${size}_$shape';
      stimTotals[stimKey] = (stimTotals[stimKey] ?? 0) + 1;
      final tsKey = '$trans|$stimKey';
      transStimCounts[tsKey] = (transStimCounts[tsKey] ?? 0) + 1;
      final tcKey = '$trans|$cue';
      transCueCounts[tcKey] = (transCueCounts[tcKey] ?? 0) + 1;
    }

    if (cueTotals['shape'] != 6 ||
        cueTotals['size'] != 6 ||
        transTotals['baseline_first'] != 1 ||
        transTotals['repeat'] != 5 ||
        transTotals['switch'] != 6 ||
        stimTotals.length != 4 ||
        stimTotals.values.any((c) => c != 3)) {
      reasons.add('CFG_INVALID_E1_OVERALL_BALANCE');
      return (profile: null, variant: null);
    }

    // Blocker 3 equivalence invariants:
    // Switch cue split must be exact 3 shape / 3 size; repeat cue split unordered {2, 3}.
    final switchShape = transCueCounts['switch|shape'] ?? 0;
    final switchSize = transCueCounts['switch|size'] ?? 0;
    final repeatShape = transCueCounts['repeat|shape'] ?? 0;
    final repeatSize = transCueCounts['repeat|size'] ?? 0;
    final repeatPair = [repeatShape, repeatSize]..sort();
    if (switchShape != 3 ||
        switchSize != 3 ||
        repeatPair[0] != 2 ||
        repeatPair[1] != 3) {
      reasons.add('CFG_INVALID_E1_CONDITION_CUE_BALANCE');
      return (profile: null, variant: null);
    }

    // Verify exact (transitionType, stimulus) distribution invariant between A and B.
    const expectedTransStim = <String, int>{
      'baseline_first|large_circle': 1,
      'repeat|large_square': 1,
      'repeat|small_circle': 2,
      'repeat|small_square': 2,
      'switch|large_circle': 2,
      'switch|large_square': 2,
      'switch|small_circle': 1,
      'switch|small_square': 1,
    };
    if (transStimCounts.length != expectedTransStim.length ||
        expectedTransStim.entries.any(
          (e) => transStimCounts[e.key] != e.value,
        )) {
      reasons.add('CFG_INVALID_E1_STIM_TRANSITION_BALANCE');
      return (profile: null, variant: null);
    }

    return (
      profile: {
        'cueTotals': cueTotals,
        'transitionTotals': transTotals,
        'stimulusTotals': SplayTreeMap<String, int>.from(stimTotals),
        'transitionStimulusCounts': transStimCounts,
        'switchCueCounts': {'shape': switchShape, 'size': switchSize},
        'unorderedRepeatCueCounts': repeatPair,
      },
      variant: 'template_$templateName',
    );
  }

  static ({Map<String, Object?>? profile, String? variant})
  _buildExecutiveStepSequencing(SessionPlan plan, List<String> reasons) {
    final trialSpecs = <Map<String, Object?>>[];
    for (final t in plan.trials) {
      final p = t.payload;
      final rows = p['rows'];
      final cols = p['cols'];
      final rule = p['ruleType'];
      final rawPositions = p['tilePositions'];
      final rawDistractors = p['distractorIds'];
      final rawExpected = p['expectedSequence'];
      final maxSel = p['maxUniqueSelections'];
      if (rows is! int ||
          cols is! int ||
          rule is! String ||
          rawPositions is! Map ||
          rawDistractors is! List ||
          rawExpected is! List ||
          maxSel is! int ||
          rows <= 0 ||
          cols <= 0 ||
          rawPositions.length != rows * cols ||
          maxSel != rawExpected.length ||
          rawExpected.isEmpty) {
        reasons.add('CFG_INVALID_E2_FIELDS');
        return (profile: null, variant: null);
      }

      final tileIds = rawPositions.values.whereType<int>().toList();
      if (tileIds.length != rawPositions.length ||
          tileIds.toSet().length != tileIds.length) {
        reasons.add('CFG_INVALID_E2_TILE_IDS');
        return (profile: null, variant: null);
      }
      final distractors = rawDistractors.whereType<int>().toList();
      final expected = rawExpected.whereType<int>().toList();
      if (distractors.length != rawDistractors.length ||
          expected.length != rawExpected.length ||
          !tileIds.toSet().containsAll(distractors)) {
        reasons.add('CFG_INVALID_E2_DISTRACTORS');
        return (profile: null, variant: null);
      }

      final validTiles =
          tileIds.where((id) => !distractors.contains(id)).toList()..sort();
      final recomputedExpected = switch (rule) {
        'ascending' || 'filtered_ascending' => validTiles,
        'descending' => validTiles.reversed.toList(),
        _ => <int>[],
      };
      if (recomputedExpected.isEmpty ||
          !listEquals(recomputedExpected, expected)) {
        reasons.add('CFG_INVALID_E2_EXPECTED_SEQ');
        return (profile: null, variant: null);
      }

      final sortedDistractors = List<int>.from(distractors)..sort();
      trialSpecs.add({
        'tier': t.tier,
        'rows': rows,
        'cols': cols,
        'ruleType': rule,
        'expectedSequence': expected,
        'distractorIds': sortedDistractors,
        'maxUniqueSelections': maxSel,
        'windowMs': t.responseWindowMs,
      });
    }

    trialSpecs.sort(
      (a, b) => CanonicalJsonCodec.encode(a).compareTo(
        CanonicalJsonCodec.encode(b),
      ),
    );
    return (profile: {'trials': trialSpecs}, variant: null);
  }

  static ({Map<String, Object?>? profile, String? variant})
  _buildVisuospatialPatternMatrix(SessionPlan plan, List<String> reasons) {
    final tuples = <Map<String, Object?>>[];
    for (final t in plan.trials) {
      final p = t.payload;
      final rows = p['rows'];
      final cols = p['cols'];
      final targetCount = p['targetCount'];
      final cells = p['targetCells'];
      final studyMs = p['studyMs'];
      final retentionMs = p['retentionMs'];
      if (rows is! int ||
          cols is! int ||
          targetCount is! int ||
          cells is! List ||
          studyMs is! int ||
          retentionMs is! int ||
          rows <= 0 ||
          cols <= 0 ||
          targetCount <= 0 ||
          studyMs <= 0 ||
          retentionMs < 0 ||
          cells.length != targetCount) {
        reasons.add('CFG_INVALID_V1_FIELDS');
        return (profile: null, variant: null);
      }
      final cellInts = cells.whereType<int>().toList();
      if (cellInts.length != targetCount ||
          cellInts.toSet().length != targetCount ||
          cellInts.any((c) => c < 0 || c >= rows * cols)) {
        reasons.add('CFG_INVALID_V1_CELLS');
        return (profile: null, variant: null);
      }
      tuples.add({
        'tier': t.tier,
        'rows': rows,
        'cols': cols,
        'targetCount': targetCount,
        'studyMs': studyMs,
        'retentionMs': retentionMs,
        'windowMs': t.responseWindowMs,
      });
    }
    tuples.sort((a, b) => CanonicalJsonCodec.encode(a).compareTo(CanonicalJsonCodec.encode(b)));
    return (profile: {'trials': tuples}, variant: null);
  }

  static List<GridPoint>? _decodePoints(Object? raw) {
    if (raw is! List || raw.isEmpty) return null;
    final pts = <GridPoint>[];
    for (final item in raw) {
      if (item is! Map || item['x'] is! int || item['y'] is! int) return null;
      pts.add((x: item['x'] as int, y: item['y'] as int));
    }
    return pts;
  }

  static GridPoint? _decodePoint(Object? raw) {
    if (raw is! Map || raw['x'] is! int || raw['y'] is! int) return null;
    return (x: raw['x'] as int, y: raw['y'] as int);
  }

  static ({Map<String, Object?>? profile, String? variant})
  _buildVisuospatialMentalRotation(SessionPlan plan, List<String> reasons) {
    if (plan.trials.length != 9) {
      reasons.add('CFG_INVALID_V2_TRIAL_COUNT');
      return (profile: null, variant: null);
    }

    final distributions = <Map<String, Object?>>[];
    for (var block = 0; block < 3; block++) {
      final blockAngles = SplayTreeMap<int, int>();
      for (var offset = 0; offset < 3; offset++) {
        final t = plan.trials[block * 3 + offset];
        final p = t.payload;
        final blocks = p['complexityBlocks'];
        final angle = p['rotationAngleDeg'];
        final disparity = p['angularDisparityDeg'];
        final expIdx = p['expectedOptionIndex'];
        final refCoords = _decodePoints(p['referenceCoords']);
        final refAnchor = _decodePoint(p['referenceAnchor']);
        final options = p['options'];

        if (blocks is! int ||
            (blocks != 4 && blocks != 5) ||
            angle is! int ||
            (angle != 90 && angle != 180 && angle != 270) ||
            disparity is! int ||
            disparity != (angle == 180 ? 180 : 90) ||
            expIdx is! int ||
            expIdx < 0 ||
            expIdx > 2 ||
            refCoords == null ||
            refAnchor == null ||
            options is! List ||
            options.length != 3) {
          reasons.add('CFG_INVALID_V2_FIELDS');
          return (profile: null, variant: null);
        }

        final optionMaps = options.whereType<Map>().toList();
        if (optionMaps.length != 3) {
          reasons.add('CFG_INVALID_V2_OPTIONS');
          return (profile: null, variant: null);
        }
        final roles = optionMaps.map((o) => o['role']?.toString()).toList();
        if (!roles.toSet().containsAll(['target', 'mirror', 'structural']) ||
            optionMaps[expIdx]['role'] != 'target') {
          reasons.add('CFG_INVALID_V2_OPTION_ROLES');
          return (profile: null, variant: null);
        }

        final targetMap = optionMaps[expIdx];
        final mirrorMap = optionMaps.firstWhere((o) => o['role'] == 'mirror');
        final structMap = optionMaps.firstWhere(
          (o) => o['role'] == 'structural',
        );

        final tCoords = _decodePoints(targetMap['coords']);
        final tAnchor = _decodePoint(targetMap['anchor']);
        final mCoords = _decodePoints(mirrorMap['coords']);
        final mAnchor = _decodePoint(mirrorMap['anchor']);
        final sCoords = _decodePoints(structMap['coords']);
        final sAnchor = _decodePoint(structMap['anchor']);
        if (tCoords == null ||
            tAnchor == null ||
            mCoords == null ||
            mAnchor == null ||
            sCoords == null ||
            sAnchor == null ||
            !VisuospatialTrialGenerator.areOptionsRotationallyUnique(
              referenceCoords: refCoords,
              referenceAnchor: refAnchor,
              targetCoords: tCoords,
              targetAnchor: tAnchor,
              mirrorCoords: mCoords,
              mirrorAnchor: mAnchor,
              structuralCoords: sCoords,
              structuralAnchor: sAnchor,
            )) {
          reasons.add('CFG_INVALID_V2_ROTATION_UNIQUENESS');
          return (profile: null, variant: null);
        }

        blockAngles[angle] = (blockAngles[angle] ?? 0) + 1;
        distributions.add({
          'tier': t.tier,
          'complexityBlocks': blocks,
          'angularDisparityDeg': disparity,
          'rotationAngleDeg': angle,
          'optionsCount': 3,
          'windowMs': t.responseWindowMs,
        });
      }
      if (blockAngles[90] != 1 ||
          blockAngles[180] != 1 ||
          blockAngles[270] != 1) {
        reasons.add('CFG_INVALID_V2_BLOCK_ANGLE_BALANCE');
        return (profile: null, variant: null);
      }
    }

    distributions.sort(
      (a, b) => CanonicalJsonCodec.encode(a).compareTo(
        CanonicalJsonCodec.encode(b),
      ),
    );
    return (profile: {'trials': distributions}, variant: null);
  }
}

/// Validated session package produced cleanly by DataQualityValidator for downstream aggregators.
class ValidatedSessionBundle {
  const ValidatedSessionBundle({
    required this.telemetry,
    required this.report,
    required this.configSignature,
    required this.plan,
    required this.planByTrialKey,
    required this.matchedResponses,
    required this.decodedPayloadsByTrialKey,
    required this.malformedPayloadTrialKeys,
    required this.verifiedFeatures,
    required this.validatedDurationMs,
  });

  final PersistedSessionTelemetry telemetry;
  final DataQualityReport report;
  final CanonicalConfigSignature configSignature;
  final SessionPlan? plan;
  final Map<String, PlannedTrial> planByTrialKey;
  final List<AssessmentResponseRecord> matchedResponses;
  final Map<String, Map<String, dynamic>> decodedPayloadsByTrialKey;
  final Set<String> malformedPayloadTrialKeys;
  final ExtractedFeatures verifiedFeatures;
  final int? validatedDurationMs;
}

/// Evaluates M1-M3 persisted telemetry integrity without fabricating unlogged transitions.
abstract final class DataQualityValidator {
  static const Set<String> _supportedActivities = {
    ActivityCodes.memoryObjectRecall,
    ActivityCodes.memoryPairMatch,
    ActivityCodes.attentionTargetScan,
    ActivityCodes.attentionRuleDiscrimination,
    ActivityCodes.executiveCueSwitch,
    ActivityCodes.executiveStepSequencing,
    ActivityCodes.visuospatialPatternMatrix,
    ActivityCodes.visuospatialMentalRotation,
  };

  static ValidatedSessionBundle validate(PersistedSessionTelemetry telemetry) {
    final s = telemetry.session;
    final issues = <DataQualityIssue>[];
    var hasBlockingErrors = false;

    // 1. Interruption & status inspection (never infer pauses from wall-clock difference).
    final InterruptionStatus interruptionStatus;
    if (s.status == 'paused') {
      interruptionStatus = InterruptionStatus.currentlyPaused;
      issues.add(
        DataQualityIssue(
          code: AnalyticsConstants.dqStatusCurrentlyPaused,
          severity: DataQualitySeverity.error,
          affectedField: 'status',
          l10nKey: AnalyticsConstants.dqStatusCurrentlyPaused,
        ),
      );
      hasBlockingErrors = true;
    } else {
      interruptionStatus = InterruptionStatus.unknown;
      issues.add(
        DataQualityIssue(
          code: AnalyticsConstants.dqContextInterruptionUnknown,
          severity: DataQualitySeverity.info,
          affectedField: 'status',
          l10nKey: AnalyticsConstants.dqContextInterruptionUnknown,
        ),
      );
      if (s.status != 'completed') {
        hasBlockingErrors = true;
        issues.add(
          DataQualityIssue(
            code: AnalyticsConstants.dqSessionNotCompleted,
            severity: DataQualitySeverity.error,
            affectedField: 'status',
            l10nKey: switch (s.status) {
              'in_progress' => AnalyticsConstants.dqStatusInProgress,
              'abandoned' => AnalyticsConstants.dqStatusAbandoned,
              _ => AnalyticsConstants.dqSessionNotCompleted,
            },
            params: {'status': s.status},
          ),
        );
      }
    }

    // 2. Activity & version validation.
    if (!_supportedActivities.contains(s.activityCode)) {
      hasBlockingErrors = true;
      issues.add(
        DataQualityIssue(
          code: AnalyticsConstants.dqInvalidActivityCode,
          severity: DataQualitySeverity.error,
          affectedField: 'activityCode',
          l10nKey: AnalyticsConstants.dqInvalidActivityCode,
          params: {'activityCode': s.activityCode},
        ),
      );
    }
    if (s.activityVersion <= 0) {
      hasBlockingErrors = true;
      issues.add(
        DataQualityIssue(
          code: AnalyticsConstants.dqUnsupportedActivityVersion,
          severity: DataQualitySeverity.error,
          affectedField: 'activityVersion',
          l10nKey: AnalyticsConstants.dqUnsupportedActivityVersion,
          params: {'activityVersion': s.activityVersion},
        ),
      );
    }

    // 3. Duration consistency invariant (`totalDurationMs == activeElapsedMs` required).
    var durationVerified = false;
    int? validatedDurationMs;
    if (s.status == 'completed') {
      if (s.totalDurationMs == null) {
        issues.add(
          DataQualityIssue(
            code: AnalyticsConstants.dqMissingTotalDuration,
            severity: DataQualitySeverity.warning,
            affectedField: 'totalDurationMs',
            l10nKey: AnalyticsConstants.dqMissingTotalDuration,
          ),
        );
      } else if (s.totalDurationMs! < 0 || s.activeElapsedMs < 0) {
        hasBlockingErrors = true;
        issues.add(
          DataQualityIssue(
            code: AnalyticsConstants.dqNegativeDuration,
            severity: DataQualitySeverity.error,
            affectedField: 'totalDurationMs',
            l10nKey: AnalyticsConstants.dqNegativeDuration,
          ),
        );
      } else if (s.totalDurationMs! != s.activeElapsedMs) {
        issues.add(
          DataQualityIssue(
            code: AnalyticsConstants.dqDurationMismatch,
            severity: DataQualitySeverity.warning,
            affectedField: 'totalDurationMs',
            l10nKey: AnalyticsConstants.dqDurationMismatch,
            params: {
              'totalDurationMs': s.totalDurationMs,
              'activeElapsedMs': s.activeElapsedMs,
            },
          ),
        );
      } else {
        durationVerified = true;
        validatedDurationMs = s.totalDurationMs;
      }
    }

    // 4. Parse & validate SessionPlan + CanonicalConfigSignature.
    SessionPlan? plan;
    var planVerified = false;
    if (s.sessionPlanJson == null || s.sessionPlanJson!.isEmpty) {
      issues.add(
        DataQualityIssue(
          code: AnalyticsConstants.dqMissingSessionPlan,
          severity: DataQualitySeverity.warning,
          affectedField: 'sessionPlanJson',
          l10nKey: AnalyticsConstants.dqMissingSessionPlan,
        ),
      );
    } else {
      try {
        final parsed = SessionPlan.fromJsonString(s.sessionPlanJson!);
        plan = parsed;
        if (parsed.trials.isEmpty) {
          issues.add(
            DataQualityIssue(
              code: AnalyticsConstants.dqMissingSessionPlan,
              severity: DataQualitySeverity.warning,
              affectedField: 'sessionPlanJson',
              l10nKey: AnalyticsConstants.dqMissingSessionPlan,
            ),
          );
        } else {
          planVerified = true;
        }
      } catch (_) {
        issues.add(
          DataQualityIssue(
            code: AnalyticsConstants.dqMalformedSessionPlan,
            severity: DataQualitySeverity.warning,
            affectedField: 'sessionPlanJson',
            l10nKey: AnalyticsConstants.dqMalformedSessionPlan,
          ),
        );
      }
    }

    final CanonicalConfigSignature configSignature;
    if (plan != null) {
      configSignature = CanonicalConfigSignatureBuilder.build(plan);
      if (!configSignature.configSignatureValid) {
        issues.add(
          DataQualityIssue(
            code: AnalyticsConstants.dqInvalidPlanInvariants,
            severity: DataQualitySeverity.warning,
            affectedField: 'sessionPlanJson',
            l10nKey: AnalyticsConstants.dqInvalidPlanInvariants,
            params: {'reasons': configSignature.invalidationReasons},
          ),
        );
      }
    } else {
      configSignature = CanonicalConfigSignatureBuilder.invalid(
        activityCode: s.activityCode,
        activityVersion: s.activityVersion,
        scheduledTrialCount: 0,
        reasons: const [AnalyticsConstants.dqMissingSessionPlan],
      );
    }

    final planByTrialKey = {
      if (plan != null)
        for (final t in plan.trials) t.trialKey: t,
    };

    // 5. Deduplicate raw responses and check unknown trial keys.
    final rawSorted = List<AssessmentResponseRecord>.from(telemetry.responses)
      ..sort((a, b) {
        final seq = a.sequenceOrder.compareTo(b.sequenceOrder);
        if (seq != 0) return seq;
        final tk = a.trialKey.compareTo(b.trialKey);
        if (tk != 0) return tk;
        final ra = a.respondedAt.compareTo(b.respondedAt);
        if (ra != 0) return ra;
        return a.id.compareTo(b.id);
      });

    final seenKeys = <String>{};
    final seenSeqs = <int>{};
    var excludedDuplicateCount = 0;
    final dedup = <AssessmentResponseRecord>[];
    for (final r in rawSorted) {
      if (!seenKeys.add(r.trialKey) || !seenSeqs.add(r.sequenceOrder)) {
        excludedDuplicateCount++;
        continue;
      }
      dedup.add(r);
    }
    if (excludedDuplicateCount > 0) {
      hasBlockingErrors = true;
      issues.add(
        DataQualityIssue(
          code: AnalyticsConstants.dqDuplicateTrialResponse,
          severity: DataQualitySeverity.error,
          affectedField: 'assessment_responses',
          excludedCount: excludedDuplicateCount,
          l10nKey: AnalyticsConstants.dqDuplicateTrialResponse,
        ),
      );
    }

    var excludedUnknownTrialKeyCount = 0;
    final matchedResponses = <AssessmentResponseRecord>[];
    for (final r in dedup) {
      if (planVerified && !planByTrialKey.containsKey(r.trialKey)) {
        excludedUnknownTrialKeyCount++;
        continue;
      }
      matchedResponses.add(r);
    }
    if (excludedUnknownTrialKeyCount > 0) {
      hasBlockingErrors = true;
      issues.add(
        DataQualityIssue(
          code: AnalyticsConstants.dqUnknownTrialKey,
          severity: DataQualitySeverity.error,
          affectedField: 'trialKey',
          excludedCount: excludedUnknownTrialKeyCount,
          l10nKey: AnalyticsConstants.dqUnknownTrialKey,
        ),
      );
    }

    // 6. Zero-response & scheduled denominator checks.
    final scheduledTrialCount =
        planVerified ? plan!.trials.length : matchedResponses.length;
    final implicitMissingTrialCount =
        planVerified
            ? math.max(0, scheduledTrialCount - matchedResponses.length)
            : 0;

    if (matchedResponses.isEmpty) {
      if (!planVerified) {
        hasBlockingErrors = true;
      }
      issues.add(
        DataQualityIssue(
          code: AnalyticsConstants.dqZeroRecordedResponses,
          severity:
              !planVerified
                  ? DataQualitySeverity.error
                  : DataQualitySeverity.warning,
          affectedField: 'assessment_responses',
          l10nKey: AnalyticsConstants.dqZeroRecordedResponses,
        ),
      );
    } else if (planVerified && implicitMissingTrialCount > 0) {
      issues.add(
        DataQualityIssue(
          code: AnalyticsConstants.dqResponseCountMismatch,
          severity: DataQualitySeverity.warning,
          affectedField: 'assessment_responses',
          excludedCount: implicitMissingTrialCount,
          l10nKey: AnalyticsConstants.dqResponseCountMismatch,
          params: {
            'scheduled': scheduledTrialCount,
            'recorded': matchedResponses.length,
          },
        ),
      );
    }

    // 7. Parse payloads & audit RT sanity.
    final decodedPayloads = <String, Map<String, dynamic>>{};
    final malformedPayloadKeys = <String>{};
    var explicitMissedCount = 0;
    var excludedInvalidRtCount = 0;
    var fastRtCount = 0;
    var outOfWindowRtCount = 0;

    for (final r in matchedResponses) {
      if (r.isMissed) {
        explicitMissedCount++;
      } else {
        if (r.responseTimeMs < 0) {
          excludedInvalidRtCount++;
        } else {
          if (r.responseTimeMs < AnalyticsConstants.fastRtWarningThresholdMs) {
            fastRtCount++;
          }
          final planned = planByTrialKey[r.trialKey];
          if (planned != null &&
              r.responseTimeMs >
                  planned.responseWindowMs +
                      AnalyticsConstants.windowOverflowGraceMs) {
            outOfWindowRtCount++;
          }
        }
      }

      if (r.responsePayloadJson == null || r.responsePayloadJson!.isEmpty) {
        malformedPayloadKeys.add(r.trialKey);
      } else {
        try {
          final raw = jsonDecode(r.responsePayloadJson!);
          if (raw is Map<String, dynamic> &&
              _isValidActivityPayload(s.activityCode, r, raw)) {
            decodedPayloads[r.trialKey] = raw;
          } else {
            malformedPayloadKeys.add(r.trialKey);
          }
        } catch (_) {
          malformedPayloadKeys.add(r.trialKey);
        }
      }
    }

    if (explicitMissedCount > 0) {
      issues.add(
        DataQualityIssue(
          code: AnalyticsConstants.dqTimedOutTrialsPresent,
          severity: DataQualitySeverity.info,
          affectedField: 'isMissed',
          excludedCount: explicitMissedCount,
          l10nKey: AnalyticsConstants.dqTimedOutTrialsPresent,
        ),
      );
    }
    if (malformedPayloadKeys.isNotEmpty) {
      issues.add(
        DataQualityIssue(
          code: AnalyticsConstants.dqMalformedResponsePayload,
          severity: DataQualitySeverity.warning,
          affectedField: 'responsePayloadJson',
          excludedCount: malformedPayloadKeys.length,
          l10nKey: AnalyticsConstants.dqMalformedResponsePayload,
        ),
      );
    }
    if (excludedInvalidRtCount > 0) {
      issues.add(
        DataQualityIssue(
          code: AnalyticsConstants.dqInvalidNegativeRt,
          severity: DataQualitySeverity.warning,
          affectedField: 'responseTimeMs',
          excludedCount: excludedInvalidRtCount,
          l10nKey: AnalyticsConstants.dqInvalidNegativeRt,
        ),
      );
    }
    if (fastRtCount > 0) {
      issues.add(
        DataQualityIssue(
          code: AnalyticsConstants.dqWarnFastOrZeroRt,
          severity: DataQualitySeverity.info,
          affectedField: 'responseTimeMs',
          excludedCount: fastRtCount,
          l10nKey: AnalyticsConstants.dqWarnFastOrZeroRt,
        ),
      );
    }
    if (outOfWindowRtCount > 0) {
      issues.add(
        DataQualityIssue(
          code: AnalyticsConstants.dqWarnRtExceedsWindow,
          severity: DataQualitySeverity.warning,
          affectedField: 'responseTimeMs',
          excludedCount: outOfWindowRtCount,
          l10nKey: AnalyticsConstants.dqWarnRtExceedsWindow,
        ),
      );
    }
    if (s.assistedByCaregiver) {
      issues.add(
        DataQualityIssue(
          code: AnalyticsConstants.dqContextCaregiverAssisted,
          severity: DataQualitySeverity.info,
          affectedField: 'assistedByCaregiver',
          l10nKey: AnalyticsConstants.dqContextCaregiverAssisted,
        ),
      );
    }

    // 8. Verify or recompute core features from stored SQLite inputs.
    final recomputed = FeatureExtractor.extract(
      activityCode: s.activityCode,
      activityVersion: s.activityVersion,
      totalScheduledTrials: scheduledTrialCount,
      responses: matchedResponses,
      completionTimeMs: validatedDurationMs ?? 0,
    );

    var storedFeaturesVerified = false;
    var recomputedFromRaw = false;
    if (s.status == 'completed') {
      final stored = telemetry.storedFeatures;
      if (stored == null || telemetry.storedAnalysis == null) {
        recomputedFromRaw = true;
        issues.add(
          DataQualityIssue(
            code: AnalyticsConstants.dqMissingStoredFeatures,
            severity: DataQualitySeverity.warning,
            affectedField: 'performance_features',
            l10nKey: AnalyticsConstants.dqMissingStoredFeatures,
          ),
        );
      } else {
        final countsMatch =
            stored.correctCount == recomputed.correctCount &&
            stored.incorrectCount == recomputed.incorrectCount &&
            stored.missedCount == recomputed.missedCount &&
            stored.validTimedResponseCount ==
                recomputed.validTimedResponseCount &&
            (stored.accuracyPct - recomputed.accuracyPct).abs() <= 0.01 &&
            (stored.meanRtMs - recomputed.meanRtMs).abs() <= 0.5;
        if (!countsMatch) {
          recomputedFromRaw = true;
          issues.add(
            DataQualityIssue(
              code: AnalyticsConstants.dqStoredFeatureMismatch,
              severity: DataQualitySeverity.warning,
              affectedField: 'performance_features',
              l10nKey: AnalyticsConstants.dqStoredFeatureMismatch,
            ),
          );
        } else {
          storedFeaturesVerified = true;
        }
      }
    }

    final report = DataQualityReport(
      sessionId: s.id,
      sessionStatus: s.status,
      interruptionStatus: interruptionStatus,
      hasBlockingErrors: hasBlockingErrors,
      planVerified: planVerified,
      storedFeaturesVerified: storedFeaturesVerified,
      recomputedFromRaw: recomputedFromRaw,
      durationVerified: durationVerified,
      assistedByCaregiver: s.assistedByCaregiver,
      scheduledTrialCount: scheduledTrialCount,
      recordedResponseCount: dedup.length,
      matchedPlanResponseCount: matchedResponses.length,
      explicitMissedCount: explicitMissedCount,
      implicitMissingTrialCount: implicitMissingTrialCount,
      malformedPayloadCount: malformedPayloadKeys.length,
      excludedDuplicateCount: excludedDuplicateCount,
      excludedUnknownTrialKeyCount: excludedUnknownTrialKeyCount,
      excludedInvalidRtCount: excludedInvalidRtCount,
      fastRtCount: fastRtCount,
      outOfWindowRtCount: outOfWindowRtCount,
      issues: issues,
    );

    return ValidatedSessionBundle(
      telemetry: telemetry,
      report: report,
      configSignature: configSignature,
      plan: plan,
      planByTrialKey: planByTrialKey,
      matchedResponses: matchedResponses,
      decodedPayloadsByTrialKey: decodedPayloads,
      malformedPayloadTrialKeys: malformedPayloadKeys,
      verifiedFeatures: recomputed,
      validatedDurationMs: validatedDurationMs,
    );
  }

  static bool _isValidFiniteUnitRatio(Object? v) =>
      v is num && v.isFinite && v >= 0.0 && v <= 1.0;

  static bool _isNonNegativeInt(Object? v) => v is int && v >= 0;

  static bool _isOptionalString(Object? v) => v == null || v is String;

  static bool _isValidLatency(Object? v, {required bool allowNull}) {
    if (v == null) return allowNull;
    return v is num && v.isFinite && v >= 0.0;
  }

  /// Validates required schema fields, types, and ranges for each activity's payload,
  /// distinguishing permitted partial/null-choice timeout payloads from `{}` or wrong types.
  static bool _isValidActivityPayload(
    String activityCode,
    AssessmentResponseRecord r,
    Map<String, dynamic> raw,
  ) {
    if (raw.isEmpty) return false;
    if (!_isOptionalString(raw['timeoutReason'])) return false;

    switch (activityCode) {
      case ActivityCodes.memoryObjectRecall:
        return _isValidFiniteUnitRatio(raw['partialRecallRatio']) &&
            _isNonNegativeInt(raw['hits']) &&
            _isNonNegativeInt(raw['omissions']) &&
            _isNonNegativeInt(raw['falsePositives']);

      case ActivityCodes.memoryPairMatch:
        final hasTarget = raw.containsKey('targetSlotIndex');
        final hasTapped = raw.containsKey('tappedSlotIndex');
        if (!hasTarget && !hasTapped) return false;
        if (hasTarget && !_isNonNegativeInt(raw['targetSlotIndex'])) {
          return false;
        }
        if (hasTapped) {
          final tapped = raw['tappedSlotIndex'];
          if (r.isMissed) {
            if (tapped != null && !_isNonNegativeInt(tapped)) return false;
          } else {
            if (!_isNonNegativeInt(tapped)) return false;
          }
        }
        return true;

      case ActivityCodes.attentionTargetScan:
        return _isValidFiniteUnitRatio(raw['partialHitRatio']) &&
            _isNonNegativeInt(raw['hits']) &&
            _isNonNegativeInt(raw['omissions']) &&
            _isNonNegativeInt(raw['commissionErrors']);

      case ActivityCodes.attentionRuleDiscrimination:
        if (raw['expectedMatch'] is! bool) return false;
        final sel = raw['userSelectedMatch'];
        return r.isMissed ? (sel == null || sel is bool) : sel is bool;

      case ActivityCodes.executiveCueSwitch:
        final trans = raw['transitionType'];
        if (trans is! String ||
            !const {'baseline_first', 'repeat', 'switch'}.contains(trans)) {
          return false;
        }
        if (raw.containsKey('selectedChoice')) {
          final choice = raw['selectedChoice'];
          if (r.isMissed) {
            if (choice != null && choice is! String) return false;
          } else if (choice is! String) {
            return false;
          }
        }
        return true;

      case ActivityCodes.executiveStepSequencing:
        return _isValidFiniteUnitRatio(raw['positionalMatchRatio']) &&
            _isNonNegativeInt(raw['distractorIntrusionCount']) &&
            _isValidLatency(raw['firstResponseLatencyMs'], allowNull: r.isMissed);

      case ActivityCodes.visuospatialPatternMatrix:
        return _isValidFiniteUnitRatio(raw['partialPatternRatio']) &&
            _isValidFiniteUnitRatio(raw['jaccardOverlap']) &&
            _isNonNegativeInt(raw['hits']) &&
            _isNonNegativeInt(raw['omissions']) &&
            _isNonNegativeInt(raw['falseAlarms']);

      case ActivityCodes.visuospatialMentalRotation:
        if (raw.containsKey('complexityBlocks') &&
            raw['complexityBlocks'] != null) {
          if (raw['complexityBlocks'] != 4 && raw['complexityBlocks'] != 5) {
            return false;
          }
        }
        if (raw.containsKey('angularDisparityDeg') &&
            raw['angularDisparityDeg'] != null) {
          if (raw['angularDisparityDeg'] != 90 &&
              raw['angularDisparityDeg'] != 180) {
            return false;
          }
        }
        final role = raw['selectedRole'];
        if (role != null &&
            role != 'target' &&
            role != 'mirror' &&
            role != 'structural') {
          return false;
        }
        if (raw.containsKey('pickedMirrorError') &&
            raw['pickedMirrorError'] != null &&
            raw['pickedMirrorError'] is! bool) {
          return false;
        }
        if (r.isMissed) {
          return raw.containsKey('complexityBlocks') ||
              raw.containsKey('angularDisparityDeg') ||
              raw.containsKey('timeoutReason');
        }
        if (!r.isCorrect) {
          return role == 'mirror' ||
              role == 'structural' ||
              raw['pickedMirrorError'] is bool;
        }
        return role == 'target' ||
            (raw['pickedMirrorError'] == false &&
                (raw.containsKey('complexityBlocks') ||
                    raw.containsKey('angularDisparityDeg')));

      default:
        return false;
    }
  }
}
