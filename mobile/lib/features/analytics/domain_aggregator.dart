import 'dart:collection';

import '../assessments/shared/assessment_models.dart';
import 'analysis_result_model.dart';

/// Groups validated sessions into canonical domains without cross-activity score blending.
abstract final class DomainAggregator {
  static const Map<String, List<String>> domainActivities = {
    'memory': [
      ActivityCodes.memoryObjectRecall,
      ActivityCodes.memoryPairMatch,
    ],
    'attention': [
      ActivityCodes.attentionTargetScan,
      ActivityCodes.attentionRuleDiscrimination,
    ],
    'executive': [
      ActivityCodes.executiveCueSwitch,
      ActivityCodes.executiveStepSequencing,
    ],
    'visuospatial': [
      ActivityCodes.visuospatialPatternMatrix,
      ActivityCodes.visuospatialMentalRotation,
    ],
  };

  static Map<String, DomainAnalytics> aggregateDomains({
    required String profileId,
    required List<SessionAnalytics> sessionAnalyses,
    required Map<String, List<LongitudinalComparison>> comparisonsByActivity,
  }) {
    final result = SplayTreeMap<String, DomainAnalytics>();

    for (final domainEntry in domainActivities.entries) {
      final domainId = domainEntry.key;
      final expectedActivities = domainEntry.value;

      final validSessionsByActivity = <String, List<SessionAnalytics>>{};
      final blockedCounts = SplayTreeMap<String, int>();
      final latestChronological = <String, LatestSessionStatusSummary>{};

      for (final s in sessionAnalyses.where((s) => s.domainId == domainId)) {
        final isValidCompleted =
            s.completenessStatus != SessionCompletenessStatus.incompleteOrInvalid &&
            !s.dataQuality.hasBlockingErrors;

        if (isValidCompleted) {
          validSessionsByActivity
              .putIfAbsent(s.activityCode, () => [])
              .add(s);
        } else {
          blockedCounts[s.activityCode] =
              (blockedCounts[s.activityCode] ?? 0) + 1;
        }
      }

      // Compute both latestValidCompleted and latestChronological independently (Blocker 6).
      final latestValidByActivity = SplayTreeMap<String, SessionAnalytics>();
      for (final code in expectedActivities) {
        final allForCode =
            sessionAnalyses.where((s) => s.activityCode == code).toList();
        final validList = validSessionsByActivity[code] ?? const [];

        if (validList.isNotEmpty) {
          latestValidByActivity[code] = validList.last;
        }

        if (allForCode.isNotEmpty) {
          final latest = allForCode.last;
          final latestIsValid =
              latest.completenessStatus !=
                  SessionCompletenessStatus.incompleteOrInvalid &&
              !latest.dataQuality.hasBlockingErrors;
          final blockingReasons =
              latest.dataQuality.issues
                  .where((i) => i.severity == DataQualitySeverity.error)
                  .map((i) => i.code)
                  .toList();
          latestChronological[code] = LatestSessionStatusSummary(
            sessionId: latest.sessionId,
            activityCode: code,
            status: latest.dataQuality.sessionStatus,
            hasBlockingErrors: latest.dataQuality.hasBlockingErrors,
            blockingReasonCodes: blockingReasons,
            startedAtEpochMs: latest.startedAtEpochMs,
            isSupersededByOlderValidSession:
                !latestIsValid && validList.isNotEmpty,
          );
        }
      }

      final covered = latestValidByActivity.keys.toList()..sort();
      final missing =
          expectedActivities.where((c) => !covered.contains(c)).toList()
            ..sort();

      final DomainCoverageStatus coverageStatus;
      if (covered.isEmpty) {
        coverageStatus = DomainCoverageStatus.empty;
      } else if (covered.length < expectedActivities.length) {
        coverageStatus = DomainCoverageStatus.partialCoverage;
      } else {
        coverageStatus = DomainCoverageStatus.fullCoverage;
      }

      final versionMixWarnings = <String>[];
      final domainComparisons = SplayTreeMap<String, List<LongitudinalComparison>>();
      var validTotalCount = 0;
      for (final code in expectedActivities) {
        final list = validSessionsByActivity[code] ?? const [];
        validTotalCount += list.length;
        final versions = list.map((s) => s.activityVersion).toSet();
        if (versions.length > 1) {
          versionMixWarnings.add(
            '$code:versions_${(versions.toList()..sort()).join("_")}',
          );
        }
        final cmp = comparisonsByActivity[code];
        if (cmp != null && cmp.isNotEmpty) {
          domainComparisons[code] = cmp;
        }
      }

      result[domainId] = DomainAnalytics(
        profileId: profileId,
        domainId: domainId,
        coverageStatus: coverageStatus,
        isConstructValidated: false,
        validCompletedSessionCount: validTotalCount,
        distinctCoveredActivitiesCount: covered.length,
        expectedActivityCount: expectedActivities.length,
        coveredActivityCodes: covered,
        missingActivityCodes: missing,
        blockedOrIncompleteCountByActivity: blockedCounts,
        latestValidCompletedSessionByActivity: latestValidByActivity,
        latestChronologicalSessionStatusByActivity: latestChronological,
        activityComparisons: domainComparisons,
        versionMixWarnings: versionMixWarnings,
        explanations: const [], // Populated downstream by ExplanationEngine
      );
    }

    return result;
  }
}
