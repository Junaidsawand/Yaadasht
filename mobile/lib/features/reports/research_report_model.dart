import '../../core/database/app_database.dart';
import '../analytics/analysis_result_model.dart';
import '../analytics/feature_extractor.dart';
import '../analytics/progress_visualization_model.dart';
import '../assessments/shared/assessment_models.dart';

/// Supported language metadata for offline M5.3 Research PDF export.
enum ResearchReportLanguage {
  english('en', 'English', true),
  urdu('ur', 'Urdu', false),
  sindhi('sd', 'Sindhi', false);

  const ResearchReportLanguage(
    this.code,
    this.englishLabel,
    this.isPdfSupported,
  );

  final String code;
  final String englishLabel;
  final bool isPdfSupported;

  static ResearchReportLanguage fromAppLocale(String code) {
    return switch (code) {
      'ur' => ResearchReportLanguage.urdu,
      'sd' => ResearchReportLanguage.sindhi,
      _ => ResearchReportLanguage.english,
    };
  }
}

/// Pure metadata block for report identification & version traceability.
class ResearchReportMetadata {
  const ResearchReportMetadata({
    required this.reportVersion,
    required this.generatedAtEpochMs,
    required this.reportingPeriodStartMs,
    required this.reportingPeriodEndMs,
    required this.reportLanguageCode,
    required this.analyticsAlgorithmVersion,
    required this.featureEngineVersion,
    required this.configSignatureVersion,
    required this.databaseSchemaVersion,
  });

  static const String currentReportVersion = 'report_m5_v1';
  static const int currentDatabaseSchemaVersion = 3;

  final String reportVersion;
  final int generatedAtEpochMs;
  final int? reportingPeriodStartMs;
  final int? reportingPeriodEndMs;
  final String reportLanguageCode;
  final String analyticsAlgorithmVersion;
  final String featureEngineVersion;
  final String configSignatureVersion;
  final int databaseSchemaVersion;
}

class ReportMetricRow {
  const ReportMetricRow({
    required this.metricId,
    required this.label,
    required this.valueText,
    required this.unitText,
    required this.shortDescription,
    required this.isAvailable,
    required this.isExploratory,
    this.withheldReasonCode,
  });

  final String metricId;
  final String label;
  final String valueText;
  final String unitText;
  final String shortDescription;
  final bool isAvailable;
  final bool isExploratory;
  final String? withheldReasonCode;
}

class ReportActivitySummarySection {
  const ReportActivitySummarySection({
    required this.activityCode,
    required this.activityTitle,
    required this.latestTimestampText,
    required this.isExploratory,
    required this.metrics,
    required this.caveats,
  });

  final String activityCode;
  final String activityTitle;
  final String latestTimestampText;
  final bool isExploratory;
  final List<ReportMetricRow> metrics;
  final List<String> caveats;
}

class ReportDomainSection {
  const ReportDomainSection({
    required this.domainId,
    required this.domainTitle,
    required this.coverageStatusLabel,
    required this.validCompletedSessionCount,
    required this.distinctCoveredActivitiesCount,
    required this.expectedActivityCount,
    required this.missingActivityTitles,
    required this.activitySummaries,
    required this.domainNotes,
  });

  final String domainId;
  final String domainTitle;
  final String coverageStatusLabel;
  final int validCompletedSessionCount;
  final int distinctCoveredActivitiesCount;
  final int expectedActivityCount;
  final List<String> missingActivityTitles;
  final List<ReportActivitySummarySection> activitySummaries;
  final List<String> domainNotes;
}

class ReportProgressRow {
  const ReportProgressRow({
    required this.sequenceLabel,
    required this.timestampText,
    required this.valueText,
    required this.contextNote,
  });

  final String sequenceLabel;
  final String timestampText;
  final String valueText;
  final String contextNote;
}

class ReportProgressSection {
  const ReportProgressSection({
    required this.activityCode,
    required this.activityTitle,
    required this.metricId,
    required this.metricTitle,
    required this.unitLabel,
    required this.state,
    required this.stateExplanation,
    required this.comparableRows,
    required this.excludedIncompleteCount,
    required this.excludedMismatchCount,
    required this.excludedWithheldCount,
  });

  final String activityCode;
  final String activityTitle;
  final String metricId;
  final String metricTitle;
  final String unitLabel;
  final ProgressTrendState state;
  final String stateExplanation;
  final List<ReportProgressRow> comparableRows;
  final int excludedIncompleteCount;
  final int excludedMismatchCount;
  final int excludedWithheldCount;
}

class ReportOverviewSummary {
  const ReportOverviewSummary({
    required this.totalRecordedSessions,
    required this.validCompletedSessions,
    required this.incompleteOrExcludedSessions,
    required this.coveredActivitiesCount,
    required this.expectedActivitiesCount,
    required this.comparableActivityCount,
  });

  final int totalRecordedSessions;
  final int validCompletedSessions;
  final int incompleteOrExcludedSessions;
  final int coveredActivitiesCount;
  final int expectedActivitiesCount;
  final int comparableActivityCount;
}

/// Complete offline snapshot assembled strictly from M4/M5 data for PDF output.
class ResearchReportData {
  const ResearchReportData({
    required this.metadata,
    required this.participantLabel,
    required this.participantRoleLabel,
    required this.safeFilename,
    required this.overview,
    required this.domains,
    required this.progressSections,
    required this.qualityAndLimitations,
  });

  static const String mandatoryEnglishDisclaimer =
      'This report summarizes recorded activity data for research and '
      'informational purposes only. Yaadasht is not a clinically validated '
      'diagnostic instrument. This report does not diagnose or predict '
      "dementia, Alzheimer's disease, mild cognitive impairment, or any "
      'other medical condition. Results should not be interpreted as a '
      'clinical assessment.';

  final ResearchReportMetadata metadata;
  final String participantLabel;
  final String participantRoleLabel;
  final String safeFilename;
  final ReportOverviewSummary overview;
  final List<ReportDomainSection> domains;
  final List<ReportProgressSection> progressSections;
  final List<String> qualityAndLimitations;
}

/// Deterministic builder translating M4/M5 state into [ResearchReportData].
abstract final class ResearchReportDataBuilder {
  static ResearchReportData build({
    required UserProfileRecord profile,
    required DeterministicProfileAnalysis analysis,
    int? generatedAtEpochMs,
  }) {
    final nowMs =
        generatedAtEpochMs ?? DateTime.now().millisecondsSinceEpoch;
    final sessions = analysis.sessionAnalyses;
    final periodStart = sessions.isEmpty ? null : sessions.first.startedAtEpochMs;
    final periodEnd = sessions.isEmpty ? null : sessions.last.startedAtEpochMs;

    final metadata = ResearchReportMetadata(
      reportVersion: ResearchReportMetadata.currentReportVersion,
      generatedAtEpochMs: nowMs,
      reportingPeriodStartMs: periodStart,
      reportingPeriodEndMs: periodEnd,
      reportLanguageCode: ResearchReportLanguage.english.code,
      analyticsAlgorithmVersion: analysis.analysisAlgorithmVersion,
      featureEngineVersion: FeatureExtractor.engineVersion,
      configSignatureVersion: analysis.configSignatureVersion,
      databaseSchemaVersion: ResearchReportMetadata.currentDatabaseSchemaVersion,
    );

    final shortId = _anonymizedShortId(profile.id);
    final participantLabel = _pdfSafeParticipantLabel(
      displayName: profile.displayName,
      shortId: shortId,
    );
    final roleLabel = switch (profile.role) {
      'caregiver' => 'Caregiver',
      'researcher' => 'Researcher',
      _ => 'Older Adult',
    };

    final validCompleted = analysis.domainAnalyses.values.fold<int>(
      0,
      (sum, d) => sum + d.validCompletedSessionCount,
    );
    final totalRecorded = sessions.length;
    final incompleteOrExcluded = totalRecorded - validCompleted;
    final coveredActivities = analysis.domainAnalyses.values.fold<int>(
      0,
      (sum, d) => sum + d.distinctCoveredActivitiesCount,
    );
    final expectedActivities = analysis.domainAnalyses.values.fold<int>(
      0,
      (sum, d) => sum + d.expectedActivityCount,
    );

    const domainOrder = ['memory', 'attention', 'executive', 'visuospatial'];
    final domainSections = <ReportDomainSection>[];

    for (final dId in domainOrder) {
      final dom = analysis.domainAnalyses[dId];
      if (dom == null) continue;
      final activitySummaries = <ReportActivitySummarySection>[];

      for (final actEntry in dom.latestValidCompletedSessionByActivity.entries) {
        final session = actEntry.value;
        activitySummaries.add(_buildActivitySection(session));
      }

      final domainNotes = <String>[
        if (dom.versionMixWarnings.isNotEmpty)
          'Configuration or activity version changes detected (${dom.versionMixWarnings.join(", ")}).',
        if (dom.blockedOrIncompleteCountByActivity.values.any((c) => c > 0))
          'Excluded incomplete or blocked attempts in domain: ${dom.blockedOrIncompleteCountByActivity.values.fold<int>(0, (a, b) => a + b)}.',
        if (dom.isConstructValidated == false)
          'Prototype grouping only; not a clinically validated domain composite score.',
      ];

      domainSections.add(
        ReportDomainSection(
          domainId: dId,
          domainTitle: _englishDomainTitle(dId),
          coverageStatusLabel: switch (dom.coverageStatus) {
            DomainCoverageStatus.empty => 'No valid completed data',
            DomainCoverageStatus.partialCoverage => 'Partial coverage',
            DomainCoverageStatus.fullCoverage => 'All prototype activities covered',
          },
          validCompletedSessionCount: dom.validCompletedSessionCount,
          distinctCoveredActivitiesCount: dom.distinctCoveredActivitiesCount,
          expectedActivityCount: dom.expectedActivityCount,
          missingActivityTitles:
              dom.missingActivityCodes.map(_englishActivityTitle).toList(),
          activitySummaries: activitySummaries,
          domainNotes: domainNotes,
        ),
      );
    }

    // Historical Progress sections backed directly by M5.2 ProgressVisualizationSelector.
    final progressSections = <ReportProgressSection>[];
    final comparableActivities = <String>{};

    for (final activityCode in ProgressVisualizationSelector.orderedActivityCodes) {
      final metricIds = ProgressVisualizationSelector.supportedMetricIdsFor(
        activityCode,
      );
      final activitySessions =
          sessions.where((s) => s.activityCode == activityCode).toList();
      if (activitySessions.isEmpty) {
        progressSections.add(
          ReportProgressSection(
            activityCode: activityCode,
            activityTitle: _englishActivityTitle(activityCode),
            metricId: 'session.scheduled_accuracy_pct',
            metricTitle: _englishMetricTitle('session.scheduled_accuracy_pct'),
            unitLabel: '%',
            state: ProgressTrendState.noRecordedSessions,
            stateExplanation:
                'No recorded sessions yet for this activity.',
            comparableRows: const [],
            excludedIncompleteCount: 0,
            excludedMismatchCount: 0,
            excludedWithheldCount: 0,
          ),
        );
        continue;
      }

      for (final metricId in metricIds) {
        final series = ProgressVisualizationSelector.selectSeries(
          analysis,
          activityCode: activityCode,
          metricId: metricId,
        );
        if (series.state == ProgressTrendState.comparableTrendAvailable) {
          comparableActivities.add(activityCode);
        }

        final rows = <ReportProgressRow>[
          for (final pt in series.points)
            ReportProgressRow(
              sequenceLabel: 'S${pt.sequenceNumber}',
              timestampText: formatIsoTimestamp(pt.startedAtEpochMs),
              valueText: _formatEnglishMetricValue(pt.observation),
              contextNote: [
                if (pt.assistedByCaregiver) 'Caregiver-assisted',
                if (pt.hasWarnings && !pt.assistedByCaregiver) 'Quality caveat',
                if (!pt.assistedByCaregiver && !pt.hasWarnings) 'Independent',
              ].join(', '),
            ),
        ];

        progressSections.add(
          ReportProgressSection(
            activityCode: activityCode,
            activityTitle: _englishActivityTitle(activityCode),
            metricId: metricId,
            metricTitle: _englishMetricTitle(metricId),
            unitLabel: _englishUnitShort(series.unit),
            state: series.state,
            stateExplanation: _progressStateMessage(series),
            comparableRows: rows,
            excludedIncompleteCount: series.incompleteOrBlockedCount,
            excludedMismatchCount: series.otherCohortMismatchCount,
            excludedWithheldCount: series.withheldInCohortCount,
          ),
        );
      }
    }

    final qualityNotes = _collectQualityAndLimitations(
      analysis: analysis,
      incompleteOrExcluded: incompleteOrExcluded,
      progressSections: progressSections,
    );

    return ResearchReportData(
      metadata: metadata,
      participantLabel: participantLabel,
      participantRoleLabel: roleLabel,
      safeFilename: buildSafeFilename(
        generatedAtEpochMs: nowMs,
        profileId: profile.id,
      ),
      overview: ReportOverviewSummary(
        totalRecordedSessions: totalRecorded,
        validCompletedSessions: validCompleted,
        incompleteOrExcludedSessions: incompleteOrExcluded,
        coveredActivitiesCount: coveredActivities,
        expectedActivitiesCount: expectedActivities,
        comparableActivityCount: comparableActivities.length,
      ),
      domains: domainSections,
      progressSections: progressSections,
      qualityAndLimitations: qualityNotes,
    );
  }

  /// Generates a privacy-preserving filename containing timestamp and short ID only.
  static String buildSafeFilename({
    required int generatedAtEpochMs,
    required String profileId,
  }) {
    final dt = DateTime.fromMillisecondsSinceEpoch(generatedAtEpochMs).toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp =
        '${dt.year}${two(dt.month)}${two(dt.day)}_${two(dt.hour)}${two(dt.minute)}';
    final shortId = _anonymizedShortId(profileId);
    return 'yaadasht_research_summary_${stamp}_$shortId.pdf';
  }

  static String formatIsoTimestamp(int epochMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs).toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
  }

  static String _anonymizedShortId(String profileId) {
    final clean = profileId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();
    if (clean.isEmpty) return 'anon';
    return clean.length <= 6 ? clean : clean.substring(0, 6);
  }

  static String _pdfSafeParticipantLabel({
    required String displayName,
    required String shortId,
  }) {
    // Strip characters outside printable ASCII so English Helvetica PDFs never render replacement boxes.
    final asciiOnly =
        displayName
            .replaceAll(RegExp(r'[^\x20-\x7E]'), '')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
    if (asciiOnly.isEmpty) {
      return 'Participant #$shortId (non-Latin alias)';
    }
    return '$asciiOnly (ID #$shortId)';
  }

  static ReportActivitySummarySection _buildActivitySection(
    SessionAnalytics session,
  ) {
    final metrics = <ReportMetricRow>[];
    final ids = <String>[
      'session.scheduled_accuracy_pct',
      'session.median_rt_ms',
      'session.response_consistency_index',
      'session.active_duration_ms',
      ...ProgressVisualizationSelector.supportedMetricIdsFor(
        session.activityCode,
      ).where((id) => !id.startsWith('session.')),
    ];

    for (final id in ids) {
      final obs = session.metricById(id);
      if (obs == null) continue;
      final isDur = id == 'session.active_duration_ms';
      metrics.add(
        ReportMetricRow(
          metricId: id,
          label: _englishMetricTitle(id),
          valueText: _formatEnglishMetricValue(obs, isDurationSeconds: isDur),
          unitText: isDur ? 'seconds (s)' : _englishUnitShort(obs.unit),
          shortDescription: _englishMetricDesc(id),
          isAvailable: obs.isAvailable,
          isExploratory: obs.isExploratory,
          withheldReasonCode: obs.isAvailable ? null : obs.eligibility.reasonCode,
        ),
      );
    }

    final caveats = <String>[
      if (session.assistedByCaregiver)
        'Caregiver assistance recorded (does not reflect independent participation).',
      if (!session.dataQuality.durationVerified)
        'Active duration withheld or unverified.',
      if (session.dataQuality.fastRtCount > 0)
        '${session.dataQuality.fastRtCount} response(s) faster than 100 ms recorded.',
      if (session.explicitMissedCount > 0 || session.implicitMissingTrialCount > 0)
        '${session.explicitMissedCount + session.implicitMissingTrialCount} timed-out or missing trial(s) recorded.',
    ];

    return ReportActivitySummarySection(
      activityCode: session.activityCode,
      activityTitle: _englishActivityTitle(session.activityCode),
      latestTimestampText: formatIsoTimestamp(session.startedAtEpochMs),
      isExploratory: session.activityAnalytics?.isExploratoryActivity ?? false,
      metrics: metrics,
      caveats: caveats,
    );
  }

  static List<String> _collectQualityAndLimitations({
    required DeterministicProfileAnalysis analysis,
    required int incompleteOrExcluded,
    required List<ReportProgressSection> progressSections,
  }) {
    final notes = <String>{};
    if (incompleteOrExcluded > 0) {
      notes.add(
        '$incompleteOrExcluded session(s) were incomplete or had blocking data-quality issues and were excluded from completed summaries and trends.',
      );
    }

    var missingPlanCount = 0;
    var durationMismatchCount = 0;
    var caregiverCount = 0;
    var fastRtSessions = 0;
    var withheldRtSessions = 0;

    for (final s in analysis.sessionAnalyses) {
      if (!s.dataQuality.planVerified) missingPlanCount++;
      if (!s.dataQuality.durationVerified) durationMismatchCount++;
      if (s.assistedByCaregiver) caregiverCount++;
      if (s.dataQuality.fastRtCount > 0) fastRtSessions++;
      final rtObs = s.commonMetrics['session.median_rt_ms'];
      if (rtObs != null &&
          !rtObs.isAvailable &&
          rtObs.eligibility.reasonCode == AnalyticsConstants.eligNoValidRt) {
        withheldRtSessions++;
      }
    }

    if (missingPlanCount > 0) {
      notes.add(
        '$missingPlanCount session(s) lacked the original SessionPlan JSON; comparisons cannot verify configuration compatibility for those records.',
      );
    }
    if (durationMismatchCount > 0) {
      notes.add(
        '$durationMismatchCount session(s) had unverified or mismatched duration counters; active duration was withheld.',
      );
    }
    if (caregiverCount > 0) {
      notes.add(
        '$caregiverCount session(s) recorded caregiver assistance; caregiver-assisted sessions are flagged separately and do not imply independent performance.',
      );
    }
    if (fastRtSessions > 0) {
      notes.add(
        '$fastRtSessions session(s) included rapid responses (< 100 ms); interpret response-time aggregates with caution.',
      );
    }
    if (withheldRtSessions > 0) {
      notes.add(
        '$withheldRtSessions session(s) recorded zero valid timed responses, so response-time metrics were withheld.',
      );
    }

    final hasMismatch = progressSections.any((p) => p.excludedMismatchCount > 0);
    if (hasMismatch) {
      notes.add(
        'Configuration incompatibility: sessions using differing cfg_v1 signatures or activity versions were excluded from shared chronological trends.',
      );
    }

    final hasSparseOnly =
        progressSections.any((p) => p.state == ProgressTrendState.singleEligibleSession);
    if (hasSparseOnly) {
      notes.add(
        'Insufficient comparable observations: activities with only one valid session require additional comparable sessions before multi-session trends can be shown.',
      );
    }

    notes.add(
      'Database schema v3 does not persist intra-session pause timestamps on completed records; completed sessions report interruption history as unknown.',
    );
    return notes.toList(growable: false);
  }

  static String _progressStateMessage(ActivityProgressSeries series) {
    return switch (series.state) {
      ProgressTrendState.noRecordedSessions =>
        'No recorded sessions yet.',
      ProgressTrendState.allSessionsExcluded =>
        'All recorded sessions (${series.totalRecordedCount}) were incomplete, blocked, or missing a verified configuration plan.',
      ProgressTrendState.noComparableSessions =>
        'Historical comparison unavailable: sessions use differing or incompatible configurations (${series.incomparabilityReasonCode ?? AnalyticsConstants.cmpConfigSignatureMismatch}).',
      ProgressTrendState.singleEligibleSession =>
        'One eligible session available (${formatIsoTimestamp(series.points.single.startedAtEpochMs)}: ${_formatEnglishMetricValue(series.points.single.observation)}). More comparable sessions are needed for a trend.',
      ProgressTrendState.metricMissingOrWithheld =>
        'Metric unavailable or withheld (${series.withheldReasonCode ?? "insufficient valid observations"}).',
      ProgressTrendState.comparableTrendAvailable =>
        '${series.points.length} comparable session(s) matched on cfg_v1 cohort.',
    };
  }

  static String _formatEnglishMetricValue(
    MetricObservation obs, {
    bool isDurationSeconds = false,
  }) {
    if (!obs.isAvailable || obs.value == null) {
      final code = obs.eligibility.reasonCode;
      return code != null ? 'Withheld ($code)' : 'Withheld';
    }
    final v = obs.value!;
    if (isDurationSeconds) {
      return '${(v / 1000.0).toStringAsFixed(1)} s';
    }
    if (obs.unit == 'ms') {
      return '${v.toStringAsFixed(0)} ms';
    }
    if (obs.unit == '%') {
      return '${v.toStringAsFixed(1)}%';
    }
    if (obs.unit == 'trials') {
      return '${v.toInt()}';
    }
    if (obs.metricId == 'session.response_consistency_index') {
      return '${v.toStringAsFixed(1)} / 100';
    }
    return v.toStringAsFixed(1);
  }

  static String _englishDomainTitle(String id) {
    return switch (id) {
      'memory' => 'Memory',
      'attention' => 'Attention',
      'executive' => 'Executive Function',
      'visuospatial' => 'Visuospatial Function',
      _ => id,
    };
  }

  static String _englishActivityTitle(String code) {
    return switch (code) {
      ActivityCodes.memoryObjectRecall => 'Everyday Object Recall (M1)',
      ActivityCodes.memoryPairMatch => 'Visual Pair Association (M2)',
      ActivityCodes.attentionTargetScan => 'Selective Target Identification (A1)',
      ActivityCodes.attentionRuleDiscrimination =>
        'Rule-Based Symbol-Digit Check (A2)',
      ActivityCodes.executiveCueSwitch => 'Alternating Cue-Rule Check (E1)',
      ActivityCodes.executiveStepSequencing =>
        'Rule-Ordered Tile Sequencing (E2)',
      ActivityCodes.visuospatialPatternMatrix =>
        'Grid Pattern Matrix Recall (V1)',
      ActivityCodes.visuospatialMentalRotation => '2D Shape Turn & Match (V2)',
      _ => code,
    };
  }

  static String _englishMetricTitle(String id) {
    return switch (id) {
      'session.scheduled_accuracy_pct' => 'Exact-Match Accuracy',
      'session.median_rt_ms' => 'Median Response Time',
      'session.response_consistency_index' => 'Response Consistency Index',
      'session.active_duration_ms' => 'Active Duration',
      'mem_recall.mean_partial_recall_pct' => 'Partial Item Recall',
      'att_scan.mean_partial_hit_pct' => 'Partial Target Hit Rate',
      'exec_switch.switch_cost_rt_ms' => 'Exploratory Switch Cost (RT)',
      'exec_seq.positional_match_pct' => 'Positional Match (Exploratory)',
      'exec_seq.first_response_latency_ms' =>
        'Mean First-Tap Latency (Exploratory)',
      'vis_matrix.jaccard_overlap_pct' => 'Mean Pattern Overlap (Jaccard)',
      'vis_rot.mirror_error_count' => 'Mirror Distractor Errors',
      'vis_rot.disparity_delta_ms' =>
        '90 deg vs 180 deg RT Difference (Exploratory)',
      _ => id,
    };
  }

  static String _englishMetricDesc(String id) {
    return switch (id) {
      'session.scheduled_accuracy_pct' =>
        'Share of scheduled steps completed with exact response.',
      'session.median_rt_ms' => 'Median latency across valid timed responses.',
      'session.response_consistency_index' =>
        'Intra-session response-time regularity index.',
      'session.active_duration_ms' =>
        'Verified active elapsed session duration.',
      'mem_recall.mean_partial_recall_pct' =>
        'Average partial object recall across scheduled trials.',
      'att_scan.mean_partial_hit_pct' =>
        'Average fraction of target symbols tapped per trial.',
      'exec_switch.switch_cost_rt_ms' =>
        'Exploratory time delta between switch and repeat cues.',
      'exec_seq.positional_match_pct' =>
        'Exploratory proportion of taps in exact ordered position.',
      'exec_seq.first_response_latency_ms' =>
        'Exploratory average delay before the first tile tap.',
      'vis_matrix.jaccard_overlap_pct' =>
        'Average spatial intersection-over-union overlap.',
      'vis_rot.mirror_error_count' =>
        'Count of mirror-flipped distractor errors.',
      'vis_rot.disparity_delta_ms' =>
        'Exploratory 4-block 180 deg minus 90 deg RT difference.',
      _ => 'Descriptive metric.',
    };
  }

  static String _englishUnitShort(String unit) {
    return switch (unit) {
      '%' => '%',
      'ms' => 'ms',
      'trials' => 'trials',
      'index_0_100' => '0-100 index',
      _ => unit,
    };
  }
}
