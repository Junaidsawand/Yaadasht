import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Canonical M4 algorithm, configuration signature, and reason-code constants.
abstract final class AnalyticsConstants {
  static const String analysisAlgorithmVersion = 'analytics_m4_v1';
  static const String configSignatureVersion = 'cfg_v1';
  static const String engineContractVersion = 'm4_contract_v1';
  static const String prototypeValidationStatus =
      'unvalidated_research_prototype';

  static const double pctQuantizationEpsilon = 0.01;
  static const double rtQuantizationEpsilonMs = 0.5;
  static const int fastRtWarningThresholdMs = 100;
  static const int windowOverflowGraceMs = 2000;

  // Data-quality codes
  static const String dqSessionNotCompleted = 'DQ_SESSION_NOT_COMPLETED';
  static const String dqStatusCurrentlyPaused = 'DQ_STATUS_CURRENTLY_PAUSED';
  static const String dqStatusInProgress = 'DQ_STATUS_IN_PROGRESS';
  static const String dqStatusAbandoned = 'DQ_STATUS_ABANDONED';
  static const String dqContextInterruptionUnknown =
      'DQ_CONTEXT_INTERRUPTION_UNKNOWN';
  static const String dqInvalidActivityCode = 'DQ_INVALID_ACTIVITY_CODE';
  static const String dqUnsupportedActivityVersion =
      'DQ_UNSUPPORTED_ACTIVITY_VERSION';
  static const String dqMissingSessionPlan = 'DQ_MISSING_SESSION_PLAN';
  static const String dqMalformedSessionPlan = 'DQ_MALFORMED_SESSION_PLAN';
  static const String dqInvalidPlanInvariants = 'DQ_INVALID_PLAN_INVARIANTS';
  static const String dqDuplicateTrialResponse = 'DQ_DUPLICATE_TRIAL_RESPONSE';
  static const String dqUnknownTrialKey = 'DQ_UNKNOWN_TRIAL_KEY';
  static const String dqMalformedResponsePayload =
      'DQ_MALFORMED_RESPONSE_PAYLOAD';
  static const String dqResponseCountMismatch = 'DQ_RESPONSE_COUNT_MISMATCH';
  static const String dqZeroRecordedResponses = 'DQ_ZERO_RECORDED_RESPONSES';
  static const String dqTimedOutTrialsPresent = 'DQ_TIMED_OUT_TRIALS_PRESENT';
  static const String dqInvalidNegativeRt = 'DQ_INVALID_NEGATIVE_RT';
  static const String dqWarnFastOrZeroRt = 'DQ_WARN_FAST_OR_ZERO_RT';
  static const String dqWarnRtExceedsWindow = 'DQ_WARN_RT_EXCEEDS_WINDOW';
  static const String dqMissingTotalDuration = 'DQ_MISSING_TOTAL_DURATION';
  static const String dqNegativeDuration = 'DQ_NEGATIVE_DURATION';
  static const String dqDurationMismatch = 'DQ_DURATION_MISMATCH';
  static const String dqMissingStoredFeatures = 'DQ_MISSING_STORED_FEATURES';
  static const String dqStoredFeatureMismatch = 'DQ_STORED_FEATURE_MISMATCH';
  static const String dqContextCaregiverAssisted =
      'DQ_CONTEXT_CAREGIVER_ASSISTED';

  // Eligibility codes
  static const String eligOk = 'ELIG_OK';
  static const String eligSessionBlocked = 'ELIG_SESSION_BLOCKED';
  static const String eligSessionNotCompleted = 'ELIG_SESSION_NOT_COMPLETED';
  static const String eligZeroScheduledTrials = 'ELIG_ZERO_SCHEDULED_TRIALS';
  static const String eligZeroAttempts = 'ELIG_ZERO_ATTEMPTS';
  static const String eligZeroErrorsForShare = 'ELIG_ZERO_ERRORS_FOR_SHARE';
  static const String eligNoValidRt = 'ELIG_NO_VALID_RT';
  static const String eligInsufficientRtForDispersion =
      'ELIG_INSUFFICIENT_RT_FOR_DISPERSION';
  static const String eligUndefinedZeroMeanRt = 'ELIG_UNDEFINED_ZERO_MEAN_RT';
  static const String eligInsufficientContrastRts =
      'ELIG_INSUFFICIENT_CONTRAST_RTS';
  static const String eligInsufficientAngleBins =
      'ELIG_INSUFFICIENT_ANGLE_BINS';
  static const String eligMissingPlanRequired = 'ELIG_MISSING_PLAN_REQUIRED';
  static const String eligMissingDuration = 'ELIG_MISSING_DURATION';
  static const String eligNegativeDuration = 'ELIG_NEGATIVE_DURATION';
  static const String eligDurationMismatch = 'ELIG_DURATION_MISMATCH';
  static const String eligNoValidPayloads = 'ELIG_NO_VALID_PAYLOADS';
  static const String eligMalformedPayloadBlocksMetric =
      'ELIG_MALFORMED_PAYLOAD_BLOCKS_METRIC';
  static const String eligNonFiniteValue = 'ELIG_NON_FINITE_VALUE';
  static const String eligConditionMissingInPlan =
      'ELIG_CONDITION_MISSING_IN_PLAN';
  static const String eligWarnImplicitMissesAsZero =
      'ELIG_WARN_IMPLICIT_MISSES_AS_ZERO';
  static const String eligWarnImplicitMissesIncluded =
      'ELIG_WARN_IMPLICIT_MISSES_INCLUDED';
  static const String eligWarnRecordedSubsetOnly =
      'ELIG_WARN_RECORDED_SUBSET_ONLY';
  static const String eligWarnMissingPlanFallback =
      'ELIG_WARN_MISSING_PLAN_FALLBACK';

  // Longitudinal comparability & caveat codes
  static const String cmpComparable = 'CMP_COMPARABLE';
  static const String cmpNoPriorComparableSession =
      'CMP_NO_PRIOR_COMPARABLE_SESSION';
  static const String cmpLatestSessionIneligible =
      'CMP_LATEST_SESSION_INELIGIBLE';
  static const String cmpIncompleteSession = 'CMP_INCOMPLETE_SESSION';
  static const String cmpBlockingDqError = 'CMP_BLOCKING_DQ_ERROR';
  static const String cmpMissingSessionPlan = 'CMP_MISSING_SESSION_PLAN';
  static const String cmpInvalidConfigSignature =
      'CMP_INVALID_CONFIG_SIGNATURE';
  static const String cmpIncompatibleActivityVersion =
      'CMP_INCOMPATIBLE_ACTIVITY_VERSION';
  static const String cmpConfigSignatureMismatch =
      'CMP_CONFIG_SIGNATURE_MISMATCH';
  static const String cmpInsufficientObservations =
      'CMP_INSUFFICIENT_OBSERVATIONS';
  static const String cmpZeroBaselineRelativeSuppressed =
      'CMP_ZERO_BASELINE_RELATIVE_SUPPRESSED';
  static const String cmpWarnCounterbalancedTemplateShift =
      'CMP_WARN_COUNTERBALANCED_TEMPLATE_SHIFT';
  static const String cmpWarnAssistanceChanged = 'CMP_WARN_ASSISTANCE_CHANGED';
  static const String cmpWarnCaregiverAssisted = 'CMP_WARN_CAREGIVER_ASSISTED';
  static const String cmpWarnLocaleChanged = 'CMP_WARN_LOCALE_CHANGED';
  static const String cmpWarnRepeatedExposure = 'CMP_WARN_REPEATED_EXPOSURE';
  static const String cmpWarnE2SpatialLayoutVaried =
      'CMP_WARN_E2_SPATIAL_LAYOUT_VARIED';
  static const String cmpWarnNonAdjacentCohortMatch =
      'CMP_WARN_NON_ADJACENT_COHORT_MATCH';

  // Domain & explanation limitation codes
  static const String domainMissingActivity = 'DOMAIN_MISSING_ACTIVITY';
  static const String expNonDiagnosticNotice = 'EXP_NON_DIAGNOSTIC_NOTICE';
  static const String expExploratoryPrototypeNote =
      'EXP_EXPLORATORY_PROTOTYPE_NOTE';
  static const String expRepeatedExposureCaveat =
      'EXP_REPEATED_EXPOSURE_CAVEAT';
  static const String expConstructNotValidated = 'EXP_CONSTRUCT_NOT_VALIDATED';
}

enum DataQualitySeverity { error, warning, info }

enum InterruptionStatus { unknown, currentlyPaused }

enum ExposureEvidenceStatus {
  none,
  verifiedTrialInteraction,
  unverifiedPriorAttemptOnly,
}

enum EligibilityStatus { eligible, eligibleWithWarnings, withheld, ineligible }

enum MetricCategory {
  completion,
  accuracy,
  reactionTime,
  consistency,
  activitySpecific,
}

enum DomainCoverageStatus { empty, partialCoverage, fullCoverage }

enum ComparabilityStatus {
  comparable,
  comparableWithWarnings,
  notComparable,
  insufficientData,
}

enum ChangeDirection {
  increased,
  decreased,
  noMeaningfulDifference,
  notComparable,
  insufficientData,
}

enum SessionCompletenessStatus {
  completedAllResponded,
  completedWithTimeouts,
  completedZeroValidResponses,
  incompleteOrInvalid,
}

enum ComparisonRole { previousSession, earliestValidBaseline, cohortAdjacent }

/// Thrown deterministically when canonical serialization receives non-finite numbers or non-String map keys.
class CanonicalSerializationException extends FormatException {
  CanonicalSerializationException(super.message);
}

/// Pure-Dart canonical JSON normalizer & RFC 6234 SHA-256 implementation (zero external deps).
///
/// Numeric serialization contract (cross-runtime Dart VM & Dart2JS/Web parity):
/// - Rejects `NaN`, `+Infinity`, and `-Infinity` with [CanonicalSerializationException].
/// - Normalizes `-0.0` to `0.0`.
/// - Encodes any finite IEEE-754 `double` equal to an exact safe integer
///   (`|v| <= 9007199254740991` and `v == v.truncateToDouble()`) in integer form (`"0"`, `"100"`)
///   so Dart VM (`double.toString()`) matches Dart Web/JS (`number.toString()`) bit-for-bit.
/// - Note: Fractional and extreme exponential doubles (>2^53 or <1e-6) rely on runtime ECMAScript/Dart
///   shortest-roundtrip `toString()`, so full RFC 8785 JCS edge compliance is not claimed beyond this contract.
abstract final class CanonicalJsonCodec {
  static const double _maxSafeIntAsDouble = 9007199254740991.0;

  /// Normalizes maps recursively with sorted keys and standardizes `-0.0` to `0.0`.
  /// Explicitly rejects non-finite doubles and non-String map keys to prevent silent data loss.
  static Object? normalizeValue(Object? value) {
    if (value == null || value is bool || value is String) {
      return value;
    }
    if (value is double) {
      if (!value.isFinite) {
        throw CanonicalSerializationException(
          'Cannot canonically serialize non-finite double value: $value',
        );
      }
      if (value == 0.0) return 0.0;
      return value;
    }
    if (value is int) {
      return value;
    }
    if (value is List) {
      return value.map(normalizeValue).toList(growable: false);
    }
    if (value is Map) {
      final sorted = SplayTreeMap<String, Object?>();
      final strKeys = <String>[];
      for (final rawKey in value.keys) {
        if (rawKey is! String) {
          throw CanonicalSerializationException(
            'CanonicalJsonCodec requires String map keys; found ${rawKey.runtimeType}.',
          );
        }
        strKeys.add(rawKey);
      }
      strKeys.sort();
      for (final key in strKeys) {
        sorted[key] = normalizeValue(value[key]);
      }
      return sorted;
    }
    throw CanonicalSerializationException(
      'Unsupported non-JSON value type in CanonicalJsonCodec: ${value.runtimeType}',
    );
  }

  static void _writeCanonical(StringBuffer buf, Object? normalized) {
    if (normalized == null) {
      buf.write('null');
    } else if (normalized is bool) {
      buf.write(normalized ? 'true' : 'false');
    } else if (normalized is String) {
      buf.write(jsonEncode(normalized));
    } else if (normalized is int) {
      buf.write(normalized.toString());
    } else if (normalized is double) {
      if (!normalized.isFinite) {
        throw CanonicalSerializationException(
          'Cannot canonically serialize non-finite double value: $normalized',
        );
      }
      if (normalized == 0.0) {
        buf.write('0');
      } else if (normalized.abs() <= _maxSafeIntAsDouble &&
          normalized == normalized.truncateToDouble()) {
        buf.write(normalized.toInt().toString());
      } else {
        buf.write(normalized.toString());
      }
    } else if (normalized is List) {
      buf.write('[');
      for (var i = 0; i < normalized.length; i++) {
        if (i > 0) buf.write(',');
        _writeCanonical(buf, normalized[i]);
      }
      buf.write(']');
    } else if (normalized is Map) {
      buf.write('{');
      var first = true;
      for (final entry in normalized.entries) {
        if (!first) buf.write(',');
        first = false;
        buf.write(jsonEncode(entry.key as String));
        buf.write(':');
        _writeCanonical(buf, entry.value);
      }
      buf.write('}');
    } else {
      throw CanonicalSerializationException(
        'Unsupported normalized value type: ${normalized.runtimeType}',
      );
    }
  }

  static String encode(Object? value) {
    final normalized = normalizeValue(value);
    final buf = StringBuffer();
    _writeCanonical(buf, normalized);
    return buf.toString();
  }

  /// Computes lowercase hex SHA-256 digest of the UTF-8 canonical JSON representation.
  static String sha256HexOfJson(Object? value) {
    return sha256Hex(utf8.encode(encode(value)));
  }

  static const List<int> _k = [
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1,
    0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
    0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
    0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
    0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
    0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
    0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
    0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
    0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
  ];

  static String sha256Hex(List<int> input) {
    final bitLen = input.length * 8;
    final padded = List<int>.from(input)..add(0x80);
    while ((padded.length % 64) != 56) {
      padded.add(0);
    }
    final high = (bitLen ~/ 0x100000000) & 0xffffffff;
    final low = bitLen & 0xffffffff;
    for (var shift = 24; shift >= 0; shift -= 8) {
      padded.add((high >> shift) & 0xff);
    }
    for (var shift = 24; shift >= 0; shift -= 8) {
      padded.add((low >> shift) & 0xff);
    }

    var h0 = 0x6a09e667;
    var h1 = 0xbb67ae85;
    var h2 = 0x3c6ef372;
    var h3 = 0xa54ff53a;
    var h4 = 0x510e527f;
    var h5 = 0x9b05688c;
    var h6 = 0x1f83d9ab;
    var h7 = 0x5be0cd19;

    final w = List<int>.filled(64, 0);
    int rotr(int x, int n) => ((x & 0xffffffff) >> n) | ((x << (32 - n)) & 0xffffffff);

    for (var chunk = 0; chunk < padded.length; chunk += 64) {
      for (var i = 0; i < 16; i++) {
        final idx = chunk + i * 4;
        w[i] =
            ((padded[idx] << 24) |
                (padded[idx + 1] << 16) |
                (padded[idx + 2] << 8) |
                padded[idx + 3]) &
            0xffffffff;
      }
      for (var i = 16; i < 64; i++) {
        final s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ ((w[i - 15] & 0xffffffff) >> 3);
        final s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ ((w[i - 2] & 0xffffffff) >> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
      }

      var a = h0;
      var b = h1;
      var c = h2;
      var d = h3;
      var e = h4;
      var f = h5;
      var g = h6;
      var h = h7;

      for (var i = 0; i < 64; i++) {
        final s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
        final ch = (e & f) ^ ((~e & 0xffffffff) & g);
        final temp1 = (h + s1 + ch + _k[i] + w[i]) & 0xffffffff;
        final s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & 0xffffffff;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xffffffff;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xffffffff;
      }

      h0 = (h0 + a) & 0xffffffff;
      h1 = (h1 + b) & 0xffffffff;
      h2 = (h2 + c) & 0xffffffff;
      h3 = (h3 + d) & 0xffffffff;
      h4 = (h4 + e) & 0xffffffff;
      h5 = (h5 + f) & 0xffffffff;
      h6 = (h6 + g) & 0xffffffff;
      h7 = (h7 + h) & 0xffffffff;
    }

    String hex32(int v) => (v & 0xffffffff).toRadixString(16).padLeft(8, '0');
    return '${hex32(h0)}${hex32(h1)}${hex32(h2)}${hex32(h3)}'
        '${hex32(h4)}${hex32(h5)}${hex32(h6)}${hex32(h7)}';
  }
}

List<String> _sortedUniqueCodes(Iterable<String> codes) {
  final list = codes.toSet().toList()..sort();
  return List<String>.unmodifiable(list);
}

@immutable
class CanonicalConfigSignature {
  CanonicalConfigSignature({
    required this.configSignatureVersion,
    required this.configSignatureValid,
    required List<String> invalidationReasons,
    required this.activityCode,
    required this.activityVersion,
    required this.scheduledTrialCount,
    required List<Map<String, int>> normalizedTierSchedule,
    required this.structuralProfile,
    this.counterbalanceVariant,
    this.baseSignatureHash,
    this.strictSignatureHash,
  }) : invalidationReasons = _sortedUniqueCodes(invalidationReasons),
       normalizedTierSchedule = List<Map<String, int>>.unmodifiable(
         normalizedTierSchedule,
       );

  final String configSignatureVersion;
  final bool configSignatureValid;
  final List<String> invalidationReasons;
  final String activityCode;
  final int activityVersion;
  final int scheduledTrialCount;
  final List<Map<String, int>> normalizedTierSchedule;
  final Map<String, Object?>? structuralProfile;
  final String? counterbalanceVariant;
  final String? baseSignatureHash;
  final String? strictSignatureHash;

  String? get cohortKey =>
      (configSignatureValid && baseSignatureHash != null)
          ? '$activityVersion|$configSignatureVersion|$baseSignatureHash'
          : null;

  Map<String, Object?> toJson() =>
      CanonicalJsonCodec.normalizeValue({
            'configSignatureVersion': configSignatureVersion,
            'configSignatureValid': configSignatureValid,
            'invalidationReasons': invalidationReasons,
            'activityCode': activityCode,
            'activityVersion': activityVersion,
            'scheduledTrialCount': scheduledTrialCount,
            'normalizedTierSchedule': normalizedTierSchedule,
            'structuralProfile': structuralProfile,
            'counterbalanceVariant': counterbalanceVariant,
            'baseSignatureHash': baseSignatureHash,
            'strictSignatureHash': strictSignatureHash,
          })!
          as Map<String, Object?>;
}

@immutable
class DataQualityIssue {
  DataQualityIssue({
    required this.code,
    required this.severity,
    this.affectedField,
    this.excludedCount,
    required this.l10nKey,
    Map<String, Object?> params = const {},
  }) : params =
           CanonicalJsonCodec.normalizeValue(params)! as Map<String, Object?>;

  final String code;
  final DataQualitySeverity severity;
  final String? affectedField;
  final int? excludedCount;
  final String l10nKey;
  final Map<String, Object?> params;

  Map<String, Object?> toJson() =>
      CanonicalJsonCodec.normalizeValue({
            'code': code,
            'severity': severity.name,
            'affectedField': affectedField,
            'excludedCount': excludedCount,
            'l10nKey': l10nKey,
            'params': params,
          })!
          as Map<String, Object?>;
}

@immutable
class DataQualityReport {
  DataQualityReport({
    required this.sessionId,
    required this.sessionStatus,
    required this.interruptionStatus,
    required this.hasBlockingErrors,
    required this.planVerified,
    required this.storedFeaturesVerified,
    required this.recomputedFromRaw,
    required this.durationVerified,
    required this.assistedByCaregiver,
    required this.scheduledTrialCount,
    required this.recordedResponseCount,
    required this.matchedPlanResponseCount,
    required this.explicitMissedCount,
    required this.implicitMissingTrialCount,
    required this.malformedPayloadCount,
    required this.excludedDuplicateCount,
    required this.excludedUnknownTrialKeyCount,
    required this.excludedInvalidRtCount,
    required this.fastRtCount,
    required this.outOfWindowRtCount,
    required List<DataQualityIssue> issues,
  }) : issues = List<DataQualityIssue>.unmodifiable(
         List<DataQualityIssue>.from(issues)..sort((a, b) {
           final sev = a.severity.index.compareTo(b.severity.index);
           if (sev != 0) return sev;
           final codeCmp = a.code.compareTo(b.code);
           if (codeCmp != 0) return codeCmp;
           final fieldCmp = (a.affectedField ?? '').compareTo(
             b.affectedField ?? '',
           );
           if (fieldCmp != 0) return fieldCmp;
           return (a.excludedCount ?? -1).compareTo(b.excludedCount ?? -1);
         }),
       );

  final String sessionId;
  final String sessionStatus;
  final InterruptionStatus interruptionStatus;
  final bool hasBlockingErrors;
  final bool planVerified;
  final bool storedFeaturesVerified;
  final bool recomputedFromRaw;
  final bool durationVerified;
  final bool assistedByCaregiver;
  final int scheduledTrialCount;
  final int recordedResponseCount;
  final int matchedPlanResponseCount;
  final int explicitMissedCount;
  final int implicitMissingTrialCount;
  final int malformedPayloadCount;
  final int excludedDuplicateCount;
  final int excludedUnknownTrialKeyCount;
  final int excludedInvalidRtCount;
  final int fastRtCount;
  final int outOfWindowRtCount;
  final List<DataQualityIssue> issues;

  bool hasCode(String code) => issues.any((i) => i.code == code);

  Map<String, Object?> toJson() =>
      CanonicalJsonCodec.normalizeValue({
            'sessionId': sessionId,
            'sessionStatus': sessionStatus,
            'interruptionStatus': interruptionStatus.name,
            'hasBlockingErrors': hasBlockingErrors,
            'planVerified': planVerified,
            'storedFeaturesVerified': storedFeaturesVerified,
            'recomputedFromRaw': recomputedFromRaw,
            'durationVerified': durationVerified,
            'assistedByCaregiver': assistedByCaregiver,
            'scheduledTrialCount': scheduledTrialCount,
            'recordedResponseCount': recordedResponseCount,
            'matchedPlanResponseCount': matchedPlanResponseCount,
            'explicitMissedCount': explicitMissedCount,
            'implicitMissingTrialCount': implicitMissingTrialCount,
            'malformedPayloadCount': malformedPayloadCount,
            'excludedDuplicateCount': excludedDuplicateCount,
            'excludedUnknownTrialKeyCount': excludedUnknownTrialKeyCount,
            'excludedInvalidRtCount': excludedInvalidRtCount,
            'fastRtCount': fastRtCount,
            'outOfWindowRtCount': outOfWindowRtCount,
            'issues': issues.map((e) => e.toJson()).toList(),
          })!
          as Map<String, Object?>;
}

@immutable
class MetricEligibility {
  MetricEligibility({
    required this.metricId,
    required this.status,
    required this.validObservationCount,
    required this.requiredMinimumObservations,
    this.reasonCode,
    List<String> warningCodes = const [],
  }) : warningCodes = _sortedUniqueCodes(warningCodes);

  final String metricId;
  final EligibilityStatus status;
  final int validObservationCount;
  final int requiredMinimumObservations;
  final String? reasonCode;
  final List<String> warningCodes;

  bool get isUsable =>
      status == EligibilityStatus.eligible ||
      status == EligibilityStatus.eligibleWithWarnings;

  Map<String, Object?> toJson() =>
      CanonicalJsonCodec.normalizeValue({
            'metricId': metricId,
            'status': status.name,
            'validObservationCount': validObservationCount,
            'requiredMinimumObservations': requiredMinimumObservations,
            'reasonCode': reasonCode,
            'warningCodes': warningCodes,
          })!
          as Map<String, Object?>;
}

@immutable
class MetricObservation {
  MetricObservation({
    required this.metricId,
    required this.category,
    required double? value,
    required this.unit,
    required this.isExploratory,
    this.prototypeValidationStatus,
    required MetricEligibility eligibility,
    required this.sourceField,
    required this.formulaId,
    Map<String, Object?> traceParameters = const {},
  }) : eligibility =
           (value != null && !value.isFinite)
               ? MetricEligibility(
                 metricId: metricId,
                 status: EligibilityStatus.withheld,
                 validObservationCount: eligibility.validObservationCount,
                 requiredMinimumObservations:
                     eligibility.requiredMinimumObservations,
                 reasonCode: AnalyticsConstants.eligNonFiniteValue,
                 warningCodes: eligibility.warningCodes,
               )
               : eligibility,
       value =
           eligibility.isUsable && value != null && value.isFinite
               ? (value == 0.0 ? 0.0 : value)
               : null,
       traceParameters =
           CanonicalJsonCodec.normalizeValue(traceParameters)!
               as Map<String, Object?>;

  final String metricId;
  final MetricCategory category;
  final double? value;
  final String unit;
  final bool isExploratory;
  final String? prototypeValidationStatus;
  final MetricEligibility eligibility;
  final String sourceField;
  final String formulaId;
  final Map<String, Object?> traceParameters;

  bool get isAvailable => eligibility.isUsable && value != null;

  Map<String, Object?> toJson() =>
      CanonicalJsonCodec.normalizeValue({
            'metricId': metricId,
            'category': category.name,
            'value': value,
            'unit': unit,
            'isExploratory': isExploratory,
            'prototypeValidationStatus': prototypeValidationStatus,
            'eligibility': eligibility.toJson(),
            'sourceField': sourceField,
            'formulaId': formulaId,
            'traceParameters': traceParameters,
          })!
          as Map<String, Object?>;
}

@immutable
class ActivityAnalytics {
  ActivityAnalytics({
    required this.sessionId,
    required this.activityCode,
    required this.activityVersion,
    required this.domainId,
    required this.trialSeed,
    required this.isExploratoryActivity,
    required Map<String, MetricObservation> metrics,
    required Map<String, Map<String, Object?>> tierBreakdown,
    required Map<String, int> timeoutReasonCounts,
    List<String> warningCodes = const [],
  }) : metrics = SplayTreeMap<String, MetricObservation>.from(metrics),
       tierBreakdown =
           CanonicalJsonCodec.normalizeValue(tierBreakdown)!
               as Map<String, Object?>,
       timeoutReasonCounts = SplayTreeMap<String, int>.from(timeoutReasonCounts),
       warningCodes = _sortedUniqueCodes(warningCodes);

  final String sessionId;
  final String activityCode;
  final int activityVersion;
  final String domainId;
  final int trialSeed;
  final bool isExploratoryActivity;
  final Map<String, MetricObservation> metrics;
  final Map<String, Object?> tierBreakdown;
  final Map<String, int> timeoutReasonCounts;
  final List<String> warningCodes;

  Map<String, Object?> toJson() =>
      CanonicalJsonCodec.normalizeValue({
            'sessionId': sessionId,
            'activityCode': activityCode,
            'activityVersion': activityVersion,
            'domainId': domainId,
            'trialSeed': trialSeed,
            'isExploratoryActivity': isExploratoryActivity,
            'metrics': {
              for (final entry in metrics.entries) entry.key: entry.value.toJson(),
            },
            'tierBreakdown': tierBreakdown,
            'timeoutReasonCounts': timeoutReasonCounts,
            'warningCodes': warningCodes,
          })!
          as Map<String, Object?>;
}

@immutable
class ExplanationItem {
  ExplanationItem({
    required this.category,
    required this.templateKey,
    required List<String> reasonCodes,
    this.metricId,
    required this.formulaSummaryCode,
    required this.sourceSessionId,
    this.comparisonSessionId,
    Map<String, Object?> measuredParameters = const {},
    List<String> limitationCodes = const [],
  }) : reasonCodes = _sortedUniqueCodes(reasonCodes),
       measuredParameters =
           CanonicalJsonCodec.normalizeValue(measuredParameters)!
               as Map<String, Object?>,
       limitationCodes = _sortedUniqueCodes(limitationCodes),
       id =
           '${sourceSessionId}_${comparisonSessionId ?? "none"}_${category}_${templateKey}_${metricId ?? "all"}';

  final String id;
  final String category;
  final String templateKey;
  final List<String> reasonCodes;
  final String? metricId;
  final String formulaSummaryCode;
  final String sourceSessionId;
  final String? comparisonSessionId;
  final Map<String, Object?> measuredParameters;
  final List<String> limitationCodes;

  Map<String, Object?> toJson() =>
      CanonicalJsonCodec.normalizeValue({
            'id': id,
            'category': category,
            'templateKey': templateKey,
            'reasonCodes': reasonCodes,
            'metricId': metricId,
            'formulaSummaryCode': formulaSummaryCode,
            'sourceSessionId': sourceSessionId,
            'comparisonSessionId': comparisonSessionId,
            'measuredParameters': measuredParameters,
            'limitationCodes': limitationCodes,
          })!
          as Map<String, Object?>;
}

int _compareExplanations(ExplanationItem a, ExplanationItem b) {
  final s1 = a.sourceSessionId.compareTo(b.sourceSessionId);
  if (s1 != 0) return s1;
  final c1 = (a.comparisonSessionId ?? '').compareTo(
    b.comparisonSessionId ?? '',
  );
  if (c1 != 0) return c1;
  final cat = a.category.compareTo(b.category);
  if (cat != 0) return cat;
  final tmpl = a.templateKey.compareTo(b.templateKey);
  if (tmpl != 0) return tmpl;
  final met = (a.metricId ?? '').compareTo(b.metricId ?? '');
  if (met != 0) return met;
  return a.id.compareTo(b.id);
}

@immutable
class SessionAnalytics {
  SessionAnalytics({
    required this.sessionId,
    required this.profileId,
    required this.domainId,
    required this.activityCode,
    required this.activityVersion,
    required this.startedAtEpochMs,
    this.completedAtEpochMs,
    required this.localeUsed,
    required this.assistedByCaregiver,
    this.legacySummaryBand,
    required this.completenessStatus,
    required this.exposureStatus,
    required this.priorSessionRecordCount,
    required this.priorSessionsWithRecordedTrialsCount,
    required this.priorAssistedWithRecordedTrialsCount,
    required this.priorCompletedSessionCount,
    required this.scheduledTrialCount,
    required this.attemptedTrialCount,
    required this.correctCount,
    required this.incorrectCount,
    required this.explicitMissedCount,
    required this.implicitMissingTrialCount,
    required this.validTimedResponseCount,
    required this.validatedDurationMs,
    required this.configSignature,
    required Map<String, MetricObservation> commonMetrics,
    this.activityAnalytics,
    required this.dataQuality,
    required List<ExplanationItem> explanations,
  }) : commonMetrics = SplayTreeMap<String, MetricObservation>.from(commonMetrics),
       explanations = List<ExplanationItem>.unmodifiable(
         List<ExplanationItem>.from(explanations)..sort(_compareExplanations),
       );

  final String sessionId;
  final String profileId;
  final String domainId;
  final String activityCode;
  final int activityVersion;
  final int startedAtEpochMs;
  final int? completedAtEpochMs;
  final String localeUsed;
  final bool assistedByCaregiver;
  final String? legacySummaryBand;
  final SessionCompletenessStatus completenessStatus;
  final ExposureEvidenceStatus exposureStatus;
  final int priorSessionRecordCount;
  final int priorSessionsWithRecordedTrialsCount;
  final int priorAssistedWithRecordedTrialsCount;
  final int priorCompletedSessionCount;
  final int scheduledTrialCount;
  final int attemptedTrialCount;
  final int correctCount;
  final int incorrectCount;
  final int explicitMissedCount;
  final int implicitMissingTrialCount;
  final int validTimedResponseCount;
  final int? validatedDurationMs;
  final CanonicalConfigSignature configSignature;
  final Map<String, MetricObservation> commonMetrics;
  final ActivityAnalytics? activityAnalytics;
  final DataQualityReport dataQuality;
  final List<ExplanationItem> explanations;

  MetricObservation? metricById(String id) =>
      commonMetrics[id] ?? activityAnalytics?.metrics[id];

  Map<String, Object?> toJson() =>
      CanonicalJsonCodec.normalizeValue({
            'sessionId': sessionId,
            'profileId': profileId,
            'domainId': domainId,
            'activityCode': activityCode,
            'activityVersion': activityVersion,
            'startedAtEpochMs': startedAtEpochMs,
            'completedAtEpochMs': completedAtEpochMs,
            'localeUsed': localeUsed,
            'assistedByCaregiver': assistedByCaregiver,
            'legacySummaryBand': legacySummaryBand,
            'completenessStatus': completenessStatus.name,
            'exposureStatus': exposureStatus.name,
            'priorSessionRecordCount': priorSessionRecordCount,
            'priorSessionsWithRecordedTrialsCount':
                priorSessionsWithRecordedTrialsCount,
            'priorAssistedWithRecordedTrialsCount':
                priorAssistedWithRecordedTrialsCount,
            'priorCompletedSessionCount': priorCompletedSessionCount,
            'scheduledTrialCount': scheduledTrialCount,
            'attemptedTrialCount': attemptedTrialCount,
            'correctCount': correctCount,
            'incorrectCount': incorrectCount,
            'explicitMissedCount': explicitMissedCount,
            'implicitMissingTrialCount': implicitMissingTrialCount,
            'validTimedResponseCount': validTimedResponseCount,
            'validatedDurationMs': validatedDurationMs,
            'configSignature': configSignature.toJson(),
            'commonMetrics': {
              for (final entry in commonMetrics.entries)
                entry.key: entry.value.toJson(),
            },
            'activityAnalytics': activityAnalytics?.toJson(),
            'dataQuality': dataQuality.toJson(),
            'explanations': explanations.map((e) => e.toJson()).toList(),
          })!
          as Map<String, Object?>;
}

@immutable
class LatestSessionStatusSummary {
  LatestSessionStatusSummary({
    required this.sessionId,
    required this.activityCode,
    required this.status,
    required this.hasBlockingErrors,
    required List<String> blockingReasonCodes,
    required this.startedAtEpochMs,
    required this.isSupersededByOlderValidSession,
  }) : blockingReasonCodes = _sortedUniqueCodes(blockingReasonCodes);

  final String sessionId;
  final String activityCode;
  final String status;
  final bool hasBlockingErrors;
  final List<String> blockingReasonCodes;
  final int startedAtEpochMs;
  final bool isSupersededByOlderValidSession;

  Map<String, Object?> toJson() =>
      CanonicalJsonCodec.normalizeValue({
            'sessionId': sessionId,
            'activityCode': activityCode,
            'status': status,
            'hasBlockingErrors': hasBlockingErrors,
            'blockingReasonCodes': blockingReasonCodes,
            'startedAtEpochMs': startedAtEpochMs,
            'isSupersededByOlderValidSession': isSupersededByOlderValidSession,
          })!
          as Map<String, Object?>;
}

@immutable
class LongitudinalComparison {
  LongitudinalComparison({
    required this.profileId,
    required this.activityCode,
    required this.activityVersion,
    required this.comparisonRole,
    required this.configSignatureVersion,
    this.baselineConfigHash,
    this.comparisonConfigHash,
    this.baselineSessionId,
    required this.comparisonSessionId,
    this.baselineStartedAtEpochMs,
    required this.comparisonStartedAtEpochMs,
    required this.isAdjacentCompletedSession,
    required this.skippedInterveningCompletedCount,
    this.skippedIncompleteAttemptCount = 0,
    required this.metricId,
    required this.unit,
    required this.earlierValue,
    required this.laterValue,
    required this.absoluteDelta,
    required this.relativeDeltaPct,
    required this.direction,
    required this.comparability,
    required this.priorSessionsWithRecordedTrialsCount,
    required this.priorCompletedSessionCount,
    List<String> warningCodes = const [],
    this.incomparabilityReasonCode,
    List<String> explanationKeys = const [],
  }) : warningCodes = _sortedUniqueCodes(warningCodes),
       explanationKeys = _sortedUniqueCodes(explanationKeys);

  final String profileId;
  final String activityCode;
  final int activityVersion;
  final ComparisonRole comparisonRole;
  final String configSignatureVersion;
  final String? baselineConfigHash;
  final String? comparisonConfigHash;
  final String? baselineSessionId;
  final String comparisonSessionId;
  final int? baselineStartedAtEpochMs;
  final int comparisonStartedAtEpochMs;
  final bool isAdjacentCompletedSession;
  final int skippedInterveningCompletedCount;
  final int skippedIncompleteAttemptCount;
  final String metricId;
  final String unit;
  final double? earlierValue;
  final double? laterValue;
  final double? absoluteDelta;
  final double? relativeDeltaPct;
  final ChangeDirection direction;
  final ComparabilityStatus comparability;
  final int priorSessionsWithRecordedTrialsCount;
  final int priorCompletedSessionCount;
  final List<String> warningCodes;
  final String? incomparabilityReasonCode;
  final List<String> explanationKeys;

  Map<String, Object?> toJson() =>
      CanonicalJsonCodec.normalizeValue({
            'profileId': profileId,
            'activityCode': activityCode,
            'activityVersion': activityVersion,
            'comparisonRole': comparisonRole.name,
            'configSignatureVersion': configSignatureVersion,
            'baselineConfigHash': baselineConfigHash,
            'comparisonConfigHash': comparisonConfigHash,
            'baselineSessionId': baselineSessionId,
            'comparisonSessionId': comparisonSessionId,
            'baselineStartedAtEpochMs': baselineStartedAtEpochMs,
            'comparisonStartedAtEpochMs': comparisonStartedAtEpochMs,
            'isAdjacentCompletedSession': isAdjacentCompletedSession,
            'skippedInterveningCompletedCount':
                skippedInterveningCompletedCount,
            'skippedIncompleteAttemptCount': skippedIncompleteAttemptCount,
            'metricId': metricId,
            'unit': unit,
            'earlierValue': earlierValue,
            'laterValue': laterValue,
            'absoluteDelta': absoluteDelta,
            'relativeDeltaPct': relativeDeltaPct,
            'direction': direction.name,
            'comparability': comparability.name,
            'priorSessionsWithRecordedTrialsCount':
                priorSessionsWithRecordedTrialsCount,
            'priorCompletedSessionCount': priorCompletedSessionCount,
            'warningCodes': warningCodes,
            'incomparabilityReasonCode': incomparabilityReasonCode,
            'explanationKeys': explanationKeys,
          })!
          as Map<String, Object?>;
}

int _compareLongitudinal(LongitudinalComparison a, LongitudinalComparison b) {
  final bStart = (a.baselineStartedAtEpochMs ?? -1).compareTo(
    b.baselineStartedAtEpochMs ?? -1,
  );
  if (bStart != 0) return bStart;
  final cStart = a.comparisonStartedAtEpochMs.compareTo(
    b.comparisonStartedAtEpochMs,
  );
  if (cStart != 0) return cStart;
  final bId = (a.baselineSessionId ?? '').compareTo(b.baselineSessionId ?? '');
  if (bId != 0) return bId;
  final cId = a.comparisonSessionId.compareTo(b.comparisonSessionId);
  if (cId != 0) return cId;
  final roleCmp = a.comparisonRole.index.compareTo(b.comparisonRole.index);
  if (roleCmp != 0) return roleCmp;
  return a.metricId.compareTo(b.metricId);
}

@immutable
class DomainAnalytics {
  DomainAnalytics({
    required this.profileId,
    required this.domainId,
    required this.coverageStatus,
    this.isConstructValidated = false,
    required this.validCompletedSessionCount,
    required this.distinctCoveredActivitiesCount,
    required this.expectedActivityCount,
    required List<String> coveredActivityCodes,
    required List<String> missingActivityCodes,
    required Map<String, int> blockedOrIncompleteCountByActivity,
    required Map<String, SessionAnalytics> latestValidCompletedSessionByActivity,
    required Map<String, LatestSessionStatusSummary>
    latestChronologicalSessionStatusByActivity,
    required Map<String, List<LongitudinalComparison>> activityComparisons,
    List<String> versionMixWarnings = const [],
    required List<ExplanationItem> explanations,
  }) : coveredActivityCodes = _sortedUniqueCodes(coveredActivityCodes),
       missingActivityCodes = _sortedUniqueCodes(missingActivityCodes),
       blockedOrIncompleteCountByActivity = SplayTreeMap<String, int>.from(
         blockedOrIncompleteCountByActivity,
       ),
       latestValidCompletedSessionByActivity =
           SplayTreeMap<String, SessionAnalytics>.from(
             latestValidCompletedSessionByActivity,
           ),
       latestChronologicalSessionStatusByActivity =
           SplayTreeMap<String, LatestSessionStatusSummary>.from(
             latestChronologicalSessionStatusByActivity,
           ),
       activityComparisons = SplayTreeMap<String, List<LongitudinalComparison>>.from({
         for (final entry in activityComparisons.entries)
           entry.key: List<LongitudinalComparison>.unmodifiable(
             List<LongitudinalComparison>.from(entry.value)
               ..sort(_compareLongitudinal),
           ),
       }),
       versionMixWarnings = _sortedUniqueCodes(versionMixWarnings),
       explanations = List<ExplanationItem>.unmodifiable(
         List<ExplanationItem>.from(explanations)..sort(_compareExplanations),
       );

  final String profileId;
  final String domainId;
  final DomainCoverageStatus coverageStatus;
  final bool isConstructValidated;
  final int validCompletedSessionCount;
  final int distinctCoveredActivitiesCount;
  final int expectedActivityCount;
  final List<String> coveredActivityCodes;
  final List<String> missingActivityCodes;
  final Map<String, int> blockedOrIncompleteCountByActivity;
  final Map<String, SessionAnalytics> latestValidCompletedSessionByActivity;
  final Map<String, LatestSessionStatusSummary>
  latestChronologicalSessionStatusByActivity;
  final Map<String, List<LongitudinalComparison>> activityComparisons;
  final List<String> versionMixWarnings;
  final List<ExplanationItem> explanations;

  Map<String, Object?> toJson() =>
      CanonicalJsonCodec.normalizeValue({
            'profileId': profileId,
            'domainId': domainId,
            'coverageStatus': coverageStatus.name,
            'isConstructValidated': isConstructValidated,
            'validCompletedSessionCount': validCompletedSessionCount,
            'distinctCoveredActivitiesCount': distinctCoveredActivitiesCount,
            'expectedActivityCount': expectedActivityCount,
            'coveredActivityCodes': coveredActivityCodes,
            'missingActivityCodes': missingActivityCodes,
            'blockedOrIncompleteCountByActivity':
                blockedOrIncompleteCountByActivity,
            'latestValidCompletedSessionByActivity': {
              for (final e in latestValidCompletedSessionByActivity.entries)
                e.key: e.value.toJson(),
            },
            'latestChronologicalSessionStatusByActivity': {
              for (final e in latestChronologicalSessionStatusByActivity.entries)
                e.key: e.value.toJson(),
            },
            'activityComparisons': {
              for (final e in activityComparisons.entries)
                e.key: e.value.map((c) => c.toJson()).toList(),
            },
            'versionMixWarnings': versionMixWarnings,
            'explanations': explanations.map((e) => e.toJson()).toList(),
          })!
          as Map<String, Object?>;
}

@immutable
class DeterministicProfileAnalysis {
  DeterministicProfileAnalysis({
    required this.profileId,
    this.analysisAlgorithmVersion = AnalyticsConstants.analysisAlgorithmVersion,
    this.configSignatureVersion = AnalyticsConstants.configSignatureVersion,
    this.isNonDiagnosticPrototype = true,
    required List<SessionAnalytics> sessionAnalyses,
    required Map<String, DomainAnalytics> domainAnalyses,
    required Map<String, List<LongitudinalComparison>> comparisonsByActivity,
    required List<ExplanationItem> profileExplanations,
  }) : sessionAnalyses = List<SessionAnalytics>.unmodifiable(
         List<SessionAnalytics>.from(sessionAnalyses)..sort((a, b) {
           final s = a.startedAtEpochMs.compareTo(b.startedAtEpochMs);
           if (s != 0) return s;
           final c = (a.completedAtEpochMs ?? -1).compareTo(
             b.completedAtEpochMs ?? -1,
           );
           if (c != 0) return c;
           return a.sessionId.compareTo(b.sessionId);
         }),
       ),
       domainAnalyses = SplayTreeMap<String, DomainAnalytics>.from(
         domainAnalyses,
       ),
       comparisonsByActivity =
           SplayTreeMap<String, List<LongitudinalComparison>>.from({
             for (final e in comparisonsByActivity.entries)
               e.key: List<LongitudinalComparison>.unmodifiable(
                 List<LongitudinalComparison>.from(e.value)
                   ..sort(_compareLongitudinal),
               ),
           }),
       profileExplanations = List<ExplanationItem>.unmodifiable(
         List<ExplanationItem>.from(profileExplanations)
           ..sort(_compareExplanations),
       );

  final String profileId;
  final String analysisAlgorithmVersion;
  final String configSignatureVersion;
  final bool isNonDiagnosticPrototype;
  final List<SessionAnalytics> sessionAnalyses;
  final Map<String, DomainAnalytics> domainAnalyses;
  final Map<String, List<LongitudinalComparison>> comparisonsByActivity;
  final List<ExplanationItem> profileExplanations;

  Map<String, Object?> toJson() =>
      CanonicalJsonCodec.normalizeValue({
            'profileId': profileId,
            'analysisAlgorithmVersion': analysisAlgorithmVersion,
            'configSignatureVersion': configSignatureVersion,
            'isNonDiagnosticPrototype': isNonDiagnosticPrototype,
            'sessionAnalyses': sessionAnalyses.map((e) => e.toJson()).toList(),
            'domainAnalyses': {
              for (final e in domainAnalyses.entries) e.key: e.value.toJson(),
            },
            'comparisonsByActivity': {
              for (final e in comparisonsByActivity.entries)
                e.key: e.value.map((c) => c.toJson()).toList(),
            },
            'profileExplanations':
                profileExplanations.map((e) => e.toJson()).toList(),
          })!
          as Map<String, Object?>;

  String toCanonicalJson() => CanonicalJsonCodec.encode(toJson());
}

@immutable
class AnalysisGenerationMetadata {
  AnalysisGenerationMetadata({
    required this.generatedAtEpochMs,
    this.engineContractVersion = AnalyticsConstants.engineContractVersion,
    required Map<String, String> sourceEngineVersionsBySessionId,
  }) : sourceEngineVersionsBySessionId = SplayTreeMap<String, String>.from(
         sourceEngineVersionsBySessionId,
       );

  final int generatedAtEpochMs;
  final String engineContractVersion;
  final Map<String, String> sourceEngineVersionsBySessionId;
}

@immutable
class ProfileAnalysisBundle {
  const ProfileAnalysisBundle({
    required this.payload,
    required this.metadata,
  });

  final DeterministicProfileAnalysis payload;
  final AnalysisGenerationMetadata metadata;
}
