import 'dart:convert';

import 'package:flutter/material.dart';

/// Canonical activity identifiers and metadata across M2 & M3 domains.
abstract final class ActivityCodes {
  static const String memoryObjectRecall = 'memory_object_recall';
  static const String memoryPairMatch = 'memory_pair_match';
  static const String attentionTargetScan = 'attention_target_scan';
  static const String attentionRuleDiscrimination =
      'attention_rule_discrimination';
  static const String executiveCueSwitch = 'executive_cue_switch';
  static const String executiveStepSequencing = 'executive_step_sequencing';
  static const String visuospatialPatternMatrix = 'visuospatial_pattern_matrix';
  static const String visuospatialMentalRotation = 'visuospatial_mental_rotation';

  static String domainFor(String activityCode) {
    return switch (activityCode) {
      memoryObjectRecall || memoryPairMatch => 'memory',
      attentionTargetScan || attentionRuleDiscrimination => 'attention',
      executiveCueSwitch || executiveStepSequencing => 'executive',
      visuospatialPatternMatrix || visuospatialMentalRotation => 'visuospatial',
      _ => throw ArgumentError('Unsupported activityCode: $activityCode'),
    };
  }
}

/// Culturally familiar everyday object catalog for Memory tasks.
enum EverydayObject {
  cup('cup', Icons.local_cafe_rounded),
  key('key', Icons.vpn_key_rounded),
  book('book', Icons.menu_book_rounded),
  lamp('lamp', Icons.lightbulb_outline_rounded),
  clock('clock', Icons.schedule_rounded),
  apple('apple', Icons.eco_rounded),
  spoon('spoon', Icons.restaurant_rounded),
  umbrella('umbrella', Icons.umbrella_rounded);

  const EverydayObject(this.id, this.icon);

  final String id;
  final IconData icon;

  static EverydayObject fromId(String id) {
    return EverydayObject.values.firstWhere((item) => item.id == id);
  }
}

/// Distinct geometric/icon symbols for Attention target scan (shape-differentiated).
enum AttentionSymbol {
  star('star', Icons.star_rounded),
  circle('circle', Icons.circle_outlined),
  square('square', Icons.crop_square_rounded),
  triangle('triangle', Icons.change_history_rounded),
  diamond('diamond', Icons.diamond_outlined),
  hexagon('hexagon', Icons.hexagon_outlined),
  heart('heart', Icons.favorite_border_rounded),
  bolt('bolt', Icons.bolt_rounded);

  const AttentionSymbol(this.id, this.icon);

  final String id;
  final IconData icon;

  static AttentionSymbol fromId(String id) {
    return AttentionSymbol.values.firstWhere((item) => item.id == id);
  }
}

/// Session lifecycle states enforced by AssessmentSessionController.
enum SessionPhase {
  idle,
  instructions,
  activeTrial,
  paused,
  completing,
  completed,
  abandoned,
}

/// Serializable trial definition stored inside SessionPlan.
class PlannedTrial {
  const PlannedTrial({
    required this.trialKey,
    required this.sequenceOrder,
    required this.tier,
    required this.responseWindowMs,
    required this.payload,
  });

  final String trialKey;
  final int sequenceOrder;
  final int tier;
  final int responseWindowMs;
  final Map<String, Object?> payload;

  Map<String, Object?> toJson() => {
    'trialKey': trialKey,
    'sequenceOrder': sequenceOrder,
    'tier': tier,
    'responseWindowMs': responseWindowMs,
    'payload': payload,
  };

  factory PlannedTrial.fromJson(Map<String, dynamic> json) {
    return PlannedTrial(
      trialKey: json['trialKey'] as String,
      sequenceOrder: json['sequenceOrder'] as int,
      tier: json['tier'] as int,
      responseWindowMs: json['responseWindowMs'] as int,
      payload: Map<String, Object?>.from(json['payload'] as Map),
    );
  }
}

/// Complete deterministic trial plan persisted on AssessmentSessions.
class SessionPlan {
  const SessionPlan({
    required this.activityCode,
    required this.activityVersion,
    required this.trialSeed,
    required this.trials,
  });

  final String activityCode;
  final int activityVersion;
  final int trialSeed;
  final List<PlannedTrial> trials;

  String toJsonString() => jsonEncode({
    'activityCode': activityCode,
    'activityVersion': activityVersion,
    'trialSeed': trialSeed,
    'trials': trials.map((t) => t.toJson()).toList(),
  });

  factory SessionPlan.fromJsonString(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final rawTrials = map['trials'] as List<dynamic>;
    return SessionPlan(
      activityCode: map['activityCode'] as String,
      activityVersion: map['activityVersion'] as int,
      trialSeed: map['trialSeed'] as int,
      trials:
          rawTrials
              .map((e) => PlannedTrial.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList(),
    );
  }
}

/// Trial response input passed from UI/controller to AssessmentRepository.
class TrialResponseInput {
  const TrialResponseInput({
    required this.trialKey,
    required this.sequenceOrder,
    required this.isCorrect,
    required this.isMissed,
    required this.responseTimeMs,
    required this.payload,
    this.attemptNumber = 1,
  });

  final String trialKey;
  final int sequenceOrder;
  final bool isCorrect;
  final bool isMissed;
  final int responseTimeMs;
  final Map<String, Object?> payload;
  final int attemptNumber;
}
