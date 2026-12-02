import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/database/app_database.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../shared/widgets/research_disclaimer_banner.dart';
import '../../shared/widgets/yaadasht_nav_card.dart';
import '../assessments/shared/assessment_l10n_helper.dart';
import 'analysis_result_model.dart';
import 'analytics_l10n.dart';

/// M5.0 Profile Analytics Dashboard consuming offline M4.1 analytics read-only.
class ProfileAnalyticsDashboardScreen extends ConsumerWidget {
  const ProfileAnalyticsDashboardScreen({super.key});

  String _roleLabel(AppLocalizations l10n, String role) {
    return switch (role) {
      'caregiver' => l10n.roleCaregiver,
      'researcher' => l10n.roleResearcher,
      _ => l10n.roleOlderAdult,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final activeProfile = ref.watch(activeProfileProvider);
    final analysisAsync = ref.watch(profileAnalysisProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.analyticsDashboardTitle)),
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
                          onPressed:
                              () => ref.invalidate(profileAnalysisProvider),
                          child: Text(l10n.retryAction),
                        ),
                      ],
                    ),
                  ),
              data: (bundle) {
                if (activeProfile == null || bundle == null) {
                  return _NoProfileDashboardView(
                    onOpenProfiles: () => context.push('/profiles'),
                    onCreateProfile: () => context.push('/profiles/new'),
                  );
                }

                return _PopulatedDashboardBody(
                  profile: activeProfile,
                  roleLabel: _roleLabel(l10n, activeProfile.role),
                  payload: bundle.payload,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NoProfileDashboardView extends StatelessWidget {
  const _NoProfileDashboardView({
    required this.onOpenProfiles,
    required this.onCreateProfile,
  });

  final VoidCallback onOpenProfiles;
  final VoidCallback onCreateProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(
            Icons.person_search_outlined,
            size: 60,
            color: YaadashtColors.textSecondary,
          ),
          const SizedBox(height: 14),
          Text(
            l10n.noActiveProfile,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.createOrSelectProfilePrompt,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: YaadashtColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: onCreateProfile,
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: Text(l10n.createProfileAction),
              ),
              OutlinedButton.icon(
                onPressed: onOpenProfiles,
                icon: const Icon(Icons.people_outline_rounded),
                label: Text(l10n.navProfiles),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const ResearchDisclaimerBanner(),
        ],
      ),
    );
  }
}

class _PopulatedDashboardBody extends StatelessWidget {
  const _PopulatedDashboardBody({
    required this.profile,
    required this.roleLabel,
    required this.payload,
  });

  final UserProfileRecord profile;
  final String roleLabel;
  final DeterministicProfileAnalysis payload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final sessions = payload.sessionAnalyses;
    final totalRecorded = sessions.length;
    final totalValidCompleted = payload.domainAnalyses.values.fold<int>(
      0,
      (sum, d) => sum + d.validCompletedSessionCount,
    );
    final incompleteOrBlocked = totalRecorded - totalValidCompleted;
    final coveredActivities = payload.domainAnalyses.values.fold<int>(
      0,
      (sum, d) => sum + d.distinctCoveredActivitiesCount,
    );
    final expectedActivities = payload.domainAnalyses.values.fold<int>(
      0,
      (sum, d) => sum + d.expectedActivityCount,
    );

    const domainOrder = ['memory', 'attention', 'executive', 'visuospatial'];
    final latestValidActivities = <SessionAnalytics>[
      for (final dId in domainOrder)
        if (payload.domainAnalyses[dId] != null)
          ...payload
              .domainAnalyses[dId]!
              .latestValidCompletedSessionByActivity
              .values,
    ];
    final recentSessions = sessions.reversed.take(3).toList(growable: false);
    final hasAnyCompleted = sessions.any(
      (s) => s.dataQuality.sessionStatus == 'completed',
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A. Profile Header
          Card(
            color: YaadashtColors.primaryContainer.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.analyticsDashboardSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: YaadashtColors.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(profile.displayName, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 2),
                  Text(roleLabel, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/profiles'),
                    icon: const Icon(Icons.swap_horiz_rounded),
                    label: Text(l10n.switchProfileAction),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // B. Assessment Overview
          _SectionTitle(l10n.analyticsSectionOverview),
          const SizedBox(height: 8),
          _AssessmentOverviewCard(
            totalRecorded: totalRecorded,
            validCompleted: totalValidCompleted,
            incompleteOrBlocked: incompleteOrBlocked,
            coveredActivities: coveredActivities,
            expectedActivities: expectedActivities,
          ),

          if (!hasAnyCompleted) ...[
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Icon(
                      Icons.assignment_outlined,
                      size: 48,
                      color: YaadashtColors.textSecondary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.historyEmptyTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.analyticsNoCompletedDesc,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: () => context.go('/assessments'),
                      icon: const Icon(Icons.extension_rounded),
                      label: Text(l10n.analyticsStartFirstActivity),
                    ),
                    if (sessions.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => context.push('/analytics/progress'),
                        icon: const Icon(Icons.show_chart_rounded),
                        label: Text(l10n.progressOpenChartsAction),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 20),

            // C. Cognitive Domain Overview
            _SectionTitle(l10n.analyticsSectionDomains),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    for (var i = 0; i < domainOrder.length; i++) ...[
                      if (payload.domainAnalyses.containsKey(domainOrder[i]))
                        _DomainSummaryTile(
                          domain: payload.domainAnalyses[domainOrder[i]]!,
                        ),
                      if (i < domainOrder.length - 1)
                        const Divider(height: 24),
                    ],
                  ],
                ),
              ),
            ),

            if (latestValidActivities.isNotEmpty) ...[
              const SizedBox(height: 20),

              // D. Activity Performance Overview (Latest valid completed per activity)
              _SectionTitle(l10n.analyticsSectionActivities),
              const SizedBox(height: 8),
              for (final actSession in latestValidActivities) ...[
                _ActivityPerformanceCard(session: actSession),
                const SizedBox(height: 10),
              ],
            ],

            const SizedBox(height: 12),

            // E. Recent Assessment Activity + History link
            _SectionTitle(l10n.analyticsSectionRecent),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < recentSessions.length; i++) ...[
                      _RecentSessionRow(session: recentSessions[i]),
                      if (i < recentSessions.length - 1)
                        const Divider(height: 20),
                    ],
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/history'),
                      icon: const Icon(Icons.history_rounded),
                      label: Text(l10n.analyticsViewDetailedHistory),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // F. Progress Overview, Charts (M5.2) & Research PDF Export (M5.3)
            _SectionTitle(l10n.analyticsSectionProgress),
            const SizedBox(height: 8),
            _ProgressOverviewCard(payload: payload),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => context.push('/analytics/progress'),
              icon: const Icon(Icons.show_chart_rounded),
              label: Text(l10n.progressOpenChartsAction),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const ValueKey('dashboard_generate_pdf_btn'),
              onPressed: () => context.push('/reports'),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(l10n.reportGenerateAction),
            ),
          ],

          const SizedBox(height: 18),

          // G. Research Information
          const ResearchDisclaimerBanner(),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.titleLarge);
  }
}

class _AssessmentOverviewCard extends StatelessWidget {
  const _AssessmentOverviewCard({
    required this.totalRecorded,
    required this.validCompleted,
    required this.incompleteOrBlocked,
    required this.coveredActivities,
    required this.expectedActivities,
  });

  final int totalRecorded;
  final int validCompleted;
  final int incompleteOrBlocked;
  final int coveredActivities;
  final int expectedActivities;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      (
        label: l10n.analyticsTotalRecorded,
        value: AnalyticsL10n.formatIsoInt(totalRecorded),
        highlight: false,
      ),
      (
        label: l10n.analyticsValidCompletedLabel,
        value: AnalyticsL10n.formatIsoInt(validCompleted),
        highlight: validCompleted > 0,
      ),
      (
        label: l10n.analyticsIncompleteBlockedLabel,
        value: AnalyticsL10n.formatIsoInt(incompleteOrBlocked),
        highlight: false,
      ),
      (
        label: l10n.analyticsCoveredActivitiesLabel,
        value:
            '${AnalyticsL10n.formatIsoInt(coveredActivities)}/${AnalyticsL10n.formatIsoInt(expectedActivities)}',
        highlight: false,
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final useTwoCols = constraints.maxWidth >= 380;
            final tileWidth =
                useTwoCols
                    ? (constraints.maxWidth - 10) / 2
                    : constraints.maxWidth;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final item in items)
                  Container(
                    width: tileWidth,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color:
                          item.highlight
                              ? YaadashtColors.primaryContainer.withValues(
                                alpha: 0.4,
                              )
                              : YaadashtColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.value,
                          style: Theme.of(
                            context,
                          ).textTheme.headlineSmall?.copyWith(
                            color: YaadashtColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.label,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DomainSummaryTile extends StatelessWidget {
  const _DomainSummaryTile({required this.domain});

  final DomainAnalytics domain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final title = AnalyticsL10n.domainTitle(l10n, domain.domainId);
    final summaryExp =
        domain.explanations
            .where((e) => e.category == 'domain_summary')
            .firstOrNull;
    final warningExps =
        domain.explanations
            .where((e) => e.category == 'data_quality_warning')
            .toList();

    final coveredNames = domain.coveredActivityCodes
        .map((c) => AssessmentL10n.activityTitle(l10n, c))
        .join('، ');
    final missingNames = domain.missingActivityCodes
        .map((c) => AssessmentL10n.activityTitle(l10n, c))
        .join('، ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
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
          const SizedBox(height: 6),
          Text(
            AnalyticsL10n.resolveExplanation(l10n, summaryExp),
            style: theme.textTheme.bodyMedium,
          ),
        ],
        if (domain.coveredActivityCodes.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            l10n.analyticsCoveredLabel(coveredNames),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: YaadashtColors.textPrimary,
            ),
          ),
        ],
        if (domain.missingActivityCodes.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            l10n.analyticsMissingLabel(missingNames),
            style: theme.textTheme.bodyMedium,
          ),
        ],
        for (final w in warningExps) ...[
          const SizedBox(height: 4),
          Text(
            AnalyticsL10n.resolveExplanation(l10n, w),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: YaadashtColors.warningText,
            ),
          ),
        ],
      ],
    );
  }
}

class _ActivityPerformanceCard extends StatelessWidget {
  const _ActivityPerformanceCard({required this.session});

  final SessionAnalytics session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isExploratory =
        session.activityAnalytics?.isExploratoryActivity ?? false;
    final hasWarnings =
        session.dataQuality.issues.any(
          (i) => i.severity != DataQualitySeverity.info,
        ) ||
        session.assistedByCaregiver;

    final accObs = session.commonMetrics['session.scheduled_accuracy_pct'];
    final medRtObs = session.commonMetrics['session.median_rt_ms'];
    final consObs = session.commonMetrics['session.response_consistency_index'];
    final durObs = session.commonMetrics['session.active_duration_ms'];
    final highlights = AnalyticsL10n.activityHighlightMetrics(l10n, session);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AssessmentL10n.activityTitle(l10n, session.activityCode),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                StatusPill(
                  label: AnalyticsL10n.domainTitle(l10n, session.domainId),
                  isUpcoming: false,
                ),
                if (isExploratory)
                  StatusPill(
                    label: l10n.analyticsExploratoryTag,
                    isUpcoming: false,
                  ),
                if (hasWarnings)
                  StatusPill(
                    label: l10n.analyticsWarningsPresent,
                    isUpcoming: true,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            _CompactMetricLine(
              label: l10n.metricAccuracy,
              value: AnalyticsL10n.formatMetricObservation(l10n, accObs),
            ),
            _CompactMetricLine(
              label: l10n.metricMedianRt,
              value: AnalyticsL10n.formatMetricObservation(l10n, medRtObs),
            ),
            _CompactMetricLine(
              label: l10n.metricConsistency,
              value: AnalyticsL10n.formatMetricObservation(l10n, consObs),
            ),
            _CompactMetricLine(
              label: l10n.metricDuration,
              value: AnalyticsL10n.formatMetricObservation(
                l10n,
                durObs,
                isDurationSeconds: true,
              ),
            ),
            for (final h in highlights)
              _CompactMetricLine(label: h.label, value: h.value),
          ],
        ),
      ),
    );
  }
}

class _RecentSessionRow extends StatelessWidget {
  const _RecentSessionRow({required this.session});

  final SessionAnalytics session;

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

    final accText = AnalyticsL10n.formatMetricObservation(
      l10n,
      session.commonMetrics['session.scheduled_accuracy_pct'],
    );
    final medRtText = AnalyticsL10n.formatMetricObservation(
      l10n,
      session.commonMetrics['session.median_rt_ms'],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                AssessmentL10n.activityTitle(l10n, session.activityCode),
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              AnalyticsL10n.formatSessionTimestamp(session.startedAtEpochMs),
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (session.legacySummaryBand != null)
          Text(
            AssessmentL10n.summaryBandText(l10n, session.legacySummaryBand!),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: YaadashtColors.textPrimary,
            ),
          ),
        if (!isBlockedOrIncomplete) ...[
          const SizedBox(height: 4),
          Text(
            '${l10n.metricAccuracy}: $accText · ${l10n.metricMedianRt}: $medRtText',
            style: theme.textTheme.bodyMedium,
          ),
        ],
        if (isBlockedOrIncomplete || hasWarnings || session.assistedByCaregiver) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (isBlockedOrIncomplete)
                StatusPill(
                  label: l10n.analyticsBlockedSessionTag,
                  isUpcoming: true,
                ),
              if (hasWarnings)
                StatusPill(
                  label: l10n.analyticsWarningsPresent,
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
      ],
    );
  }
}

class _ProgressOverviewCard extends StatelessWidget {
  const _ProgressOverviewCard({required this.payload});

  final DeterministicProfileAnalysis payload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final entries = payload.comparisonsByActivity.entries.toList();

    if (entries.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(l10n.analyticsNoProgressYet, style: theme.textTheme.bodyMedium),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < entries.length; i++) ...[
              _ActivityProgressBlock(
                activityCode: entries[i].key,
                comparisons: entries[i].value,
                targetSession: payload.sessionAnalyses
                    .where((s) => s.activityCode == entries[i].key)
                    .lastOrNull,
              ),
              if (i < entries.length - 1) const Divider(height: 22),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActivityProgressBlock extends StatelessWidget {
  const _ActivityProgressBlock({
    required this.activityCode,
    required this.comparisons,
    required this.targetSession,
  });

  final String activityCode;
  final List<LongitudinalComparison> comparisons;
  final SessionAnalytics? targetSession;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final title = AssessmentL10n.activityTitle(l10n, activityCode);

    // Prefer primary previousSession comparisons; fall back to earliestValidBaseline if sole session.
    final prevCmps =
        comparisons
            .where((c) => c.comparisonRole == ComparisonRole.previousSession)
            .toList();
    final activeCmps = prevCmps.isNotEmpty ? prevCmps : comparisons;

    final isSingleNoBaseline =
        prevCmps.isEmpty &&
        activeCmps.every(
          (c) =>
              c.incomparabilityReasonCode ==
              AnalyticsConstants.cmpNoPriorComparableSession,
        );

    final primaryPairBlocked = activeCmps
        .where((c) => c.comparability == ComparabilityStatus.notComparable)
        .firstOrNull;

    final validDeltaExplanations = <ExplanationItem>[
      if (targetSession != null)
        ...targetSession!.explanations.where(
          (e) =>
              e.category == 'longitudinal_difference' &&
              (e.metricId == 'session.scheduled_accuracy_pct' ||
                  e.metricId == 'session.median_rt_ms'),
        ),
    ];

    final exposureWarning =
        targetSession?.explanations
            .where((e) => e.category == 'repeated_exposure_caveat')
            .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        if (isSingleNoBaseline)
          Text(
            l10n.analyticsNoComparableBaseline,
            style: theme.textTheme.bodyMedium,
          )
        else if (validDeltaExplanations.isNotEmpty) ...[
          for (final exp in validDeltaExplanations) ...[
            Text(
              AnalyticsL10n.resolveExplanation(l10n, exp),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: YaadashtColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
          ],
          if (exposureWarning != null)
            Text(
              AnalyticsL10n.resolveExplanation(l10n, exposureWarning),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: YaadashtColors.warningText,
              ),
            ),
        ] else if (primaryPairBlocked != null) ...[
          Text(
            AnalyticsL10n.resolveExplanation(
              l10n,
              ExplanationItem(
                category: 'incomparable_sessions',
                templateKey: 'expSessionsNotComparable',
                reasonCodes: [
                  primaryPairBlocked.incomparabilityReasonCode ??
                      AnalyticsConstants.cmpConfigSignatureMismatch,
                ],
                metricId: primaryPairBlocked.metricId,
                formulaSummaryCode: 'FORMULA_CONFIG_COMPARABILITY',
                sourceSessionId: primaryPairBlocked.comparisonSessionId,
                measuredParameters: {
                  'metricId': primaryPairBlocked.metricId,
                  'reasonCode': primaryPairBlocked.incomparabilityReasonCode,
                },
              ),
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: YaadashtColors.warningText,
            ),
          ),
        ] else ...[
          Text(l10n.analyticsNoProgressYet, style: theme.textTheme.bodyMedium),
        ],
      ],
    );
  }
}

class _CompactMetricLine extends StatelessWidget {
  const _CompactMetricLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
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
