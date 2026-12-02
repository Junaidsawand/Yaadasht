import 'dart:collection';

import 'analysis_result_model.dart';
import 'analytics_repository.dart';
import 'data_quality_validator.dart';
import 'domain_aggregator.dart';
import 'explanation_engine.dart';
import 'longitudinal_analyzer.dart';
import 'performance_aggregator.dart';

/// Orchestrates M4 offline analytics, longitudinal comparison, and rule-based explainability.
class AnalyticsService {
  AnalyticsService(
    this._repository, {
    int Function()? nowEpochMs,
  }) : _nowEpochMs = nowEpochMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  final AnalyticsRepository _repository;
  final int Function() _nowEpochMs;

  Future<ProfileAnalysisBundle> analyzeProfile(String profileId) async {
    final telemetry = await _repository.loadProfileTelemetry(profileId);
    return analyzeSnapshot(telemetry);
  }

  /// Pure synchronous entry point allowing deterministic offline unit testing over snapshots.
  /// Deterministically sorts [snapshot.sessions] by `(startedAt, completedAt ?? -1, id)` BEFORE
  /// computing validation, prior-exposure bookkeeping, longitudinal comparisons, and domains.
  ProfileAnalysisBundle analyzeSnapshot(ProfileTelemetrySnapshot snapshot) {
    final sortedSessions = List<PersistedSessionTelemetry>.from(
      snapshot.sessions,
    )..sort((a, b) {
      final sa = a.session;
      final sb = b.session;
      final s = sa.startedAt.compareTo(sb.startedAt);
      if (s != 0) return s;
      final c = (sa.completedAt ?? -1).compareTo(sb.completedAt ?? -1);
      if (c != 0) return c;
      return sa.id.compareTo(sb.id);
    });

    final sourceVersions = SplayTreeMap<String, String>();
    final rawValidated = <ValidatedSessionBundle>[];

    for (final entry in sortedSessions) {
      rawValidated.add(DataQualityValidator.validate(entry));
      if (entry.storedAnalysis != null) {
        sourceVersions[entry.session.id] = entry.storedAnalysis!.engineVersion;
      }
    }

    // Track prior session bookkeeping per activity using chronological snapshot order.
    final priorAllByActivity = <String, List<ValidatedSessionBundle>>{};
    final bareSessionAnalyses = <SessionAnalytics>[];

    for (final v in rawValidated) {
      final s = v.telemetry.session;
      final priors = priorAllByActivity[s.activityCode] ?? const [];
      final priorWithTrials =
          priors.where((p) => p.matchedResponses.isNotEmpty).toList();
      final priorAssistedWithTrials =
          priorWithTrials
              .where((p) => p.telemetry.session.assistedByCaregiver)
              .length;
      final priorCompleted =
          priors
              .where(
                (p) =>
                    p.telemetry.session.status == 'completed' &&
                    !p.report.hasBlockingErrors,
              )
              .length;

      final bookkeeping = PriorSessionBookkeeping(
        priorSessionRecordCount: priors.length,
        priorSessionsWithRecordedTrialsCount: priorWithTrials.length,
        priorAssistedWithRecordedTrialsCount: priorAssistedWithTrials,
        priorCompletedSessionCount: priorCompleted,
      );

      bareSessionAnalyses.add(
        PerformanceAggregator.aggregateSession(
          validated: v,
          prior: bookkeeping,
        ),
      );
      priorAllByActivity.putIfAbsent(s.activityCode, () => []).add(v);
    }

    final comparisonsByActivity = LongitudinalAnalyzer.analyzeProfile(
      profileId: snapshot.profileId,
      sessionAnalyses: bareSessionAnalyses,
    );
    final allComparisons = [
      for (final list in comparisonsByActivity.values) ...list,
    ];

    final explainedSessions = bareSessionAnalyses
        .map(
          (session) => SessionAnalytics(
            sessionId: session.sessionId,
            profileId: session.profileId,
            domainId: session.domainId,
            activityCode: session.activityCode,
            activityVersion: session.activityVersion,
            startedAtEpochMs: session.startedAtEpochMs,
            completedAtEpochMs: session.completedAtEpochMs,
            localeUsed: session.localeUsed,
            assistedByCaregiver: session.assistedByCaregiver,
            legacySummaryBand: session.legacySummaryBand,
            completenessStatus: session.completenessStatus,
            exposureStatus: session.exposureStatus,
            priorSessionRecordCount: session.priorSessionRecordCount,
            priorSessionsWithRecordedTrialsCount:
                session.priorSessionsWithRecordedTrialsCount,
            priorAssistedWithRecordedTrialsCount:
                session.priorAssistedWithRecordedTrialsCount,
            priorCompletedSessionCount: session.priorCompletedSessionCount,
            scheduledTrialCount: session.scheduledTrialCount,
            attemptedTrialCount: session.attemptedTrialCount,
            correctCount: session.correctCount,
            incorrectCount: session.incorrectCount,
            explicitMissedCount: session.explicitMissedCount,
            implicitMissingTrialCount: session.implicitMissingTrialCount,
            validTimedResponseCount: session.validTimedResponseCount,
            validatedDurationMs: session.validatedDurationMs,
            configSignature: session.configSignature,
            commonMetrics: session.commonMetrics,
            activityAnalytics: session.activityAnalytics,
            dataQuality: session.dataQuality,
            explanations: ExplanationEngine.explainSession(
              session: session,
              comparisonsForSession: allComparisons,
            ),
          ),
        )
        .toList(growable: false);

    final rawDomains = DomainAggregator.aggregateDomains(
      profileId: snapshot.profileId,
      sessionAnalyses: explainedSessions,
      comparisonsByActivity: comparisonsByActivity,
    );

    final explainedDomains = SplayTreeMap<String, DomainAnalytics>();
    final profileExplanations = <ExplanationItem>[];
    for (final entry in rawDomains.entries) {
      final domExp = ExplanationEngine.explainDomain(entry.value);
      explainedDomains[entry.key] = DomainAnalytics(
        profileId: entry.value.profileId,
        domainId: entry.value.domainId,
        coverageStatus: entry.value.coverageStatus,
        isConstructValidated: entry.value.isConstructValidated,
        validCompletedSessionCount: entry.value.validCompletedSessionCount,
        distinctCoveredActivitiesCount:
            entry.value.distinctCoveredActivitiesCount,
        expectedActivityCount: entry.value.expectedActivityCount,
        coveredActivityCodes: entry.value.coveredActivityCodes,
        missingActivityCodes: entry.value.missingActivityCodes,
        blockedOrIncompleteCountByActivity:
            entry.value.blockedOrIncompleteCountByActivity,
        latestValidCompletedSessionByActivity:
            entry.value.latestValidCompletedSessionByActivity,
        latestChronologicalSessionStatusByActivity:
            entry.value.latestChronologicalSessionStatusByActivity,
        activityComparisons: entry.value.activityComparisons,
        versionMixWarnings: entry.value.versionMixWarnings,
        explanations: domExp,
      );
      profileExplanations.addAll(domExp);
    }
    for (final s in explainedSessions) {
      profileExplanations.addAll(s.explanations);
    }

    final payload = DeterministicProfileAnalysis(
      profileId: snapshot.profileId,
      sessionAnalyses: explainedSessions,
      domainAnalyses: explainedDomains,
      comparisonsByActivity: comparisonsByActivity,
      profileExplanations: profileExplanations,
    );

    final metadata = AnalysisGenerationMetadata(
      generatedAtEpochMs: _nowEpochMs(),
      sourceEngineVersionsBySessionId: sourceVersions,
    );

    return ProfileAnalysisBundle(payload: payload, metadata: metadata);
  }
}
