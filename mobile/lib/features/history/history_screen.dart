import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../shared/widgets/research_disclaimer_banner.dart';
import '../../shared/widgets/yaadasht_nav_card.dart';
import '../analytics/analysis_result_model.dart';
import '../analytics/analytics_l10n.dart';
import '../assessments/shared/assessment_l10n_helper.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final activeProfile = ref.watch(activeProfileProvider);
    final analysisAsync = ref.watch(profileAnalysisProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.historyTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: analysisAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error:
                  (_, __) => Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 48,
                          color: YaadashtColors.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.errorGenericLoad,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 14),
                        OutlinedButton(
                          onPressed: () => ref.invalidate(profileAnalysisProvider),
                          child: Text(l10n.retryAction),
                        ),
                      ],
                    ),
                  ),
              data: (bundle) {
                if (activeProfile == null || bundle == null) {
                  return _EmptyHistoryView(
                    totalRecorded: 0,
                    incompleteCount: 0,
                    noProfileSelected: true,
                    onOpenProfiles: () => context.push('/profiles'),
                    onStartActivity: () => context.go('/assessments'),
                  );
                }

                final payload = bundle.payload;
                final sessions = payload.sessionAnalyses;
                final completedSessions =
                    sessions
                        .where((s) => s.dataQuality.sessionStatus == 'completed')
                        .toList();

                if (completedSessions.isEmpty) {
                  return _EmptyHistoryView(
                    totalRecorded: sessions.length,
                    incompleteCount: sessions.length,
                    noProfileSelected: false,
                    onOpenProfiles: () => context.push('/profiles'),
                    onStartActivity: () => context.go('/assessments'),
                  );
                }

                final totalValidCompleted = payload.domainAnalyses.values
                    .fold<int>(0, (sum, d) => sum + d.validCompletedSessionCount);
                final nonValidCount = sessions.length - totalValidCompleted;
                final orderedNewestFirst = sessions.reversed.toList(
                  growable: false,
                );
                const domainOrder = [
                  'memory',
                  'attention',
                  'executive',
                  'visuospatial',
                ];

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        color: YaadashtColors.primaryContainer.withValues(
                          alpha: 0.45,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activeProfile.displayName,
                                style: theme.textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.completionSubtitle,
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  StatusPill(
                                    label: l10n.analyticsValidCompletedCount(
                                      AnalyticsL10n.formatIsoInt(sessions.length),
                                      AnalyticsL10n.formatIsoInt(
                                        totalValidCompleted,
                                      ),
                                    ),
                                    isUpcoming: totalValidCompleted == 0,
                                  ),
                                  if (nonValidCount > 0)
                                    StatusPill(
                                      label: l10n.analyticsIncompleteCountNote(
                                        nonValidCount,
                                      ),
                                      isUpcoming: true,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.analyticsSectionDomains,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      for (final domainId in domainOrder)
                        if (payload.domainAnalyses.containsKey(domainId)) ...[
                          _DomainOverviewCard(
                            domain: payload.domainAnalyses[domainId]!,
                          ),
                          const SizedBox(height: 10),
                        ],
                      const SizedBox(height: 12),
                      Text(
                        l10n.analyticsSectionSessions,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      for (final s in orderedNewestFirst) ...[
                        _SessionHistoryCard(
                          session: s,
                          comparisons:
                              payload.comparisonsByActivity[s.activityCode]
                                  ?.where((c) => c.comparisonSessionId == s.sessionId)
                                  .toList() ??
                              const [],
                        ),
                        const SizedBox(height: 12),
                      ],
                      const SizedBox(height: 6),
                      const ResearchDisclaimerBanner(),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyHistoryView extends StatelessWidget {
  const _EmptyHistoryView({
    required this.totalRecorded,
    required this.incompleteCount,
    required this.noProfileSelected,
    required this.onOpenProfiles,
    required this.onStartActivity,
  });

  final int totalRecorded;
  final int incompleteCount;
  final bool noProfileSelected;
  final VoidCallback onOpenProfiles;
  final VoidCallback onStartActivity;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.history_toggle_off_rounded,
            size: 64,
            color: YaadashtColors.textSecondary,
          ),
          const SizedBox(height: 14),
          Text(
            l10n.historyEmptyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 10),
          Text(
            noProfileSelected
                ? l10n.createOrSelectProfilePrompt
                : l10n.historyEmptyBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: YaadashtColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: YaadashtColors.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              l10n.historySessionCount(totalRecorded),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (!noProfileSelected && incompleteCount > 0) ...[
            const SizedBox(height: 10),
            StatusPill(
              label: l10n.analyticsIncompleteCountNote(incompleteCount),
              isUpcoming: true,
            ),
          ],
          const SizedBox(height: 20),
          if (noProfileSelected)
            OutlinedButton.icon(
              onPressed: onOpenProfiles,
              icon: const Icon(Icons.people_outline_rounded),
              label: Text(l10n.navProfiles),
            )
          else
            FilledButton.icon(
              onPressed: onStartActivity,
              icon: const Icon(Icons.extension_rounded),
              label: Text(l10n.analyticsStartFirstActivity),
            ),
          const SizedBox(height: 20),
          const ResearchDisclaimerBanner(),
        ],
      ),
    );
  }
}

class _DomainOverviewCard extends StatelessWidget {
  const _DomainOverviewCard({required this.domain});

  final DomainAnalytics domain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final domainName = AnalyticsL10n.domainTitle(l10n, domain.domainId);
    final summaryExp =
        domain.explanations
            .where((e) => e.category == 'domain_summary')
            .firstOrNull;
    final secondaryExps =
        domain.explanations
            .where((e) => e.category != 'domain_summary')
            .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(domainName, style: theme.textTheme.titleMedium),
                ),
                const SizedBox(width: 8),
                StatusPill(
                  label:
                      '${AnalyticsL10n.formatIsoInt(domain.distinctCoveredActivitiesCount)}/${AnalyticsL10n.formatIsoInt(domain.expectedActivityCount)}',
                  isUpcoming:
                      domain.coverageStatus != DomainCoverageStatus.fullCoverage,
                ),
              ],
            ),
            if (summaryExp != null) ...[
              const SizedBox(height: 8),
              Text(
                AnalyticsL10n.resolveExplanation(l10n, summaryExp),
                style: theme.textTheme.bodyMedium,
              ),
            ],
            for (final exp in secondaryExps) ...[
              const SizedBox(height: 6),
              Text(
                '• ${AnalyticsL10n.resolveExplanation(l10n, exp)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color:
                      exp.category == 'data_quality_warning'
                          ? YaadashtColors.warningText
                          : YaadashtColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SessionHistoryCard extends StatelessWidget {
  const _SessionHistoryCard({
    required this.session,
    required this.comparisons,
  });

  final SessionAnalytics session;
  final List<LongitudinalComparison> comparisons;

  String _formatTimestamp(int epochMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs).toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '\u2066${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}\u2069';
  }

  String _formatMetricValue(
    AppLocalizations l10n,
    MetricObservation? obs, {
    bool isDurationSeconds = false,
  }) {
    if (obs == null || !obs.isAvailable || obs.value == null) {
      final code = obs?.eligibility.reasonCode;
      if (obs != null &&
          (obs.metricId == 'session.mean_rt_ms' ||
              obs.metricId == 'session.median_rt_ms') &&
          code == AnalyticsConstants.eligNoValidRt) {
        return l10n.metricsNotAvailableRt;
      }
      return code != null
          ? '${l10n.analyticsMetricWithheld} ($code)'
          : l10n.analyticsMetricWithheld;
    }

    final val = obs.value!;
    if (isDurationSeconds) {
      return l10n.secondsUnit(AnalyticsL10n.formatIsoNum(val / 1000.0));
    }
    if (obs.unit == 'ms') {
      return l10n.millisecondsUnit(AnalyticsL10n.formatIsoNum(val, decimals: 0));
    }
    if (obs.unit == '%') {
      return '${AnalyticsL10n.formatIsoNum(val)}%';
    }
    if (obs.unit == 'trials') {
      return AnalyticsL10n.formatIsoInt(val);
    }
    if (obs.metricId == 'session.response_consistency_index') {
      return '${AnalyticsL10n.formatIsoNum(val)} / 100';
    }
    return AnalyticsL10n.formatIsoNum(val);
  }

  List<(String label, String value)> _activitySpecificRows(
    AppLocalizations l10n,
  ) {
    final act = session.activityAnalytics;
    if (act == null) return const [];
    final rows = <(String, String)>[];

    void addMetric(String id) {
      final obs = act.metrics[id];
      if (obs == null) return;
      rows.add((
        AnalyticsL10n.metricLabel(l10n, id),
        _formatMetricValue(l10n, obs),
      ));
    }

    switch (session.activityCode) {
      case 'memory_object_recall':
        addMetric('mem_recall.mean_partial_recall_pct');
      case 'attention_target_scan':
        addMetric('att_scan.mean_partial_hit_pct');
      case 'executive_cue_switch':
        addMetric('exec_switch.switch_cost_rt_ms');
      case 'executive_step_sequencing':
        addMetric('exec_seq.positional_match_pct');
        addMetric('exec_seq.first_response_latency_ms');
      case 'visuospatial_pattern_matrix':
        addMetric('vis_matrix.jaccard_overlap_pct');
      case 'visuospatial_mental_rotation':
        addMetric('vis_rot.mirror_error_count');
        addMetric('vis_rot.disparity_delta_ms');
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dq = session.dataQuality;
    final isBlockedOrIncomplete =
        dq.hasBlockingErrors ||
        session.completenessStatus ==
            SessionCompletenessStatus.incompleteOrInvalid;
    final hasWarnings =
        dq.issues.any((i) => i.severity != DataQualitySeverity.info);
    final isExploratory =
        session.activityAnalytics?.isExploratoryActivity ?? false;

    final accObs = session.commonMetrics['session.scheduled_accuracy_pct'];
    final medRtObs = session.commonMetrics['session.median_rt_ms'];
    final consObs = session.commonMetrics['session.response_consistency_index'];
    final durObs = session.commonMetrics['session.active_duration_ms'];

    final hasOnlyNoBaselineCmp =
        comparisons.isNotEmpty &&
        comparisons.every(
          (c) =>
              c.incomparabilityReasonCode ==
              AnalyticsConstants.cmpNoPriorComparableSession,
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AssessmentL10n.activityTitle(l10n, session.activityCode),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatTimestamp(session.startedAtEpochMs),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isExploratory ||
                isBlockedOrIncomplete ||
                hasWarnings ||
                session.assistedByCaregiver) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (isExploratory)
                    StatusPill(
                      label: l10n.analyticsExploratoryTag,
                      isUpcoming: false,
                    ),
                  if (isBlockedOrIncomplete)
                    StatusPill(
                      label: l10n.analyticsBlockedSessionTag,
                      isUpcoming: true,
                    ),
                  if (session.assistedByCaregiver)
                    StatusPill(
                      label: l10n.caregiverAssistedLabel,
                      isUpcoming: true,
                    ),
                ],
              ),
            ],
            if (session.legacySummaryBand != null) ...[
              const SizedBox(height: 8),
              Text(
                AssessmentL10n.summaryBandText(
                  l10n,
                  session.legacySummaryBand!,
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: YaadashtColors.textPrimary,
                ),
              ),
            ],
            const SizedBox(height: 10),
            const Divider(height: 1),
            _HistoryMetricRow(
              label: l10n.metricAccuracy,
              value: _formatMetricValue(l10n, accObs),
            ),
            _HistoryMetricRow(
              label: l10n.metricMedianRt,
              value: _formatMetricValue(l10n, medRtObs),
            ),
            _HistoryMetricRow(
              label: l10n.metricConsistency,
              value: _formatMetricValue(l10n, consObs),
            ),
            _HistoryMetricRow(
              label: l10n.metricDuration,
              value: _formatMetricValue(
                l10n,
                durObs,
                isDurationSeconds: true,
              ),
            ),
            for (final pair in _activitySpecificRows(l10n))
              _HistoryMetricRow(label: pair.$1, value: pair.$2),
            if (hasOnlyNoBaselineCmp) ...[
              const SizedBox(height: 6),
              Text(
                l10n.analyticsNoComparableBaseline,
                style: theme.textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 4),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 8),
              title: Text(
                l10n.analyticsSessionDetailsLabel,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: YaadashtColors.primaryDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              children: [
                for (final exp in session.explanations)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• '),
                        Expanded(
                          child: Text(
                            AnalyticsL10n.resolveExplanation(l10n, exp),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color:
                                  exp.category == 'data_quality_warning'
                                      ? YaadashtColors.warningText
                                      : YaadashtColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryMetricRow extends StatelessWidget {
  const _HistoryMetricRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: YaadashtColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
