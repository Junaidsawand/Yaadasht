import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../shared/widgets/research_disclaimer_banner.dart';
import '../../shared/widgets/yaadasht_nav_card.dart';
import '../assessments/shared/assessment_l10n_helper.dart';
import 'analysis_result_model.dart';
import 'analytics_l10n.dart';
import 'progress_visualization_model.dart';
import 'trend_line_chart.dart';

/// M5.2 Activity Progress Visualization screen strictly reading M4 outputs.
class ProgressVisualizationScreen extends ConsumerStatefulWidget {
  const ProgressVisualizationScreen({super.key, this.initialActivityCode});

  final String? initialActivityCode;

  @override
  ConsumerState<ProgressVisualizationScreen> createState() =>
      _ProgressVisualizationScreenState();
}

class _ProgressVisualizationScreenState
    extends ConsumerState<ProgressVisualizationScreen> {
  String? _selectedActivityCode;
  String? _selectedMetricId;
  int? _selectedPointIndex;

  @override
  void initState() {
    super.initState();
    _selectedActivityCode = widget.initialActivityCode;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final activeProfile = ref.watch(activeProfileProvider);
    final analysisAsync = ref.watch(profileAnalysisProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.progressVizTitle)),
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
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 48,
                          color: YaadashtColors.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.noActiveProfile,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.createOrSelectProfilePrompt,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () => context.push('/profiles'),
                          child: Text(l10n.navProfiles),
                        ),
                      ],
                    ),
                  );
                }

                final payload = bundle.payload;
                final activityCode =
                    _selectedActivityCode != null &&
                            ProgressVisualizationSelector.orderedActivityCodes
                                .contains(_selectedActivityCode)
                        ? _selectedActivityCode!
                        : ProgressVisualizationSelector.defaultActivityCode(
                          payload,
                        );
                final metricsForActivity = ProgressVisualizationSelector
                    .supportedMetricIdsFor(activityCode);
                final metricId =
                    _selectedMetricId != null &&
                            metricsForActivity.contains(_selectedMetricId)
                        ? _selectedMetricId!
                        : metricsForActivity.first;

                final series = ProgressVisualizationSelector.selectSeries(
                  payload,
                  activityCode: activityCode,
                  metricId: metricId,
                );

                final selectedIdx =
                    series.points.isEmpty
                        ? 0
                        : (_selectedPointIndex ?? (series.points.length - 1))
                            .clamp(0, series.points.length - 1);

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Non-diagnostic descriptive banner header
                      Card(
                        color: YaadashtColors.primaryContainer.withValues(
                          alpha: 0.45,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.progressVizSubtitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: YaadashtColors.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.progressMetricScopeNote,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: YaadashtColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Activity Selector
                      Text(
                        l10n.progressSelectActivityLabel,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final code
                              in ProgressVisualizationSelector
                                  .orderedActivityCodes)
                            ChoiceChip(
                              key: ValueKey('progress_act_$code'),
                              label: Text(
                                AssessmentL10n.activityTitle(l10n, code),
                              ),
                              selected: code == activityCode,
                              onSelected: (_) {
                                setState(() {
                                  _selectedActivityCode = code;
                                  _selectedMetricId = null;
                                  _selectedPointIndex = null;
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Metric Selector (single-unit per chart)
                      Text(
                        l10n.progressSelectMetricLabel,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final mId in metricsForActivity)
                            ChoiceChip(
                              key: ValueKey('progress_metric_$mId'),
                              label: Text(AnalyticsL10n.metricLabel(l10n, mId)),
                              selected: mId == metricId,
                              onSelected: (_) {
                                setState(() {
                                  _selectedMetricId = mId;
                                  _selectedPointIndex = null;
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Main Visualization or Explicit State Panel
                      _ProgressSeriesBody(
                        series: series,
                        selectedPointIndex: selectedIdx,
                        onSelectPoint: (idx) {
                          setState(() => _selectedPointIndex = idx);
                        },
                      ),

                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () => context.push('/history'),
                        icon: const Icon(Icons.history_rounded),
                        label: Text(l10n.analyticsViewDetailedHistory),
                      ),
                      const SizedBox(height: 14),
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

class _ProgressSeriesBody extends StatelessWidget {
  const _ProgressSeriesBody({
    required this.series,
    required this.selectedPointIndex,
    required this.onSelectPoint,
  });

  final ActivityProgressSeries series;
  final int selectedPointIndex;
  final ValueChanged<int> onSelectPoint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final activityTitle = AssessmentL10n.activityTitle(
      l10n,
      series.activityCode,
    );
    final metricTitle = AnalyticsL10n.metricLabel(l10n, series.metricId);
    final unitLabel = AnalyticsL10n.metricUnitLabel(l10n, series.unit);
    final metricDesc = AnalyticsL10n.metricDescription(l10n, series.metricId);

    switch (series.state) {
      case ProgressTrendState.noRecordedSessions:
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(
                  Icons.timeline_outlined,
                  size: 46,
                  color: YaadashtColors.textSecondary,
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.progressEmptyNoSessions,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () => context.go('/assessments'),
                  icon: const Icon(Icons.extension_rounded),
                  label: Text(l10n.analyticsStartFirstActivity),
                ),
              ],
            ),
          ),
        );

      case ProgressTrendState.allSessionsExcluded:
        return _NoticeStateCard(
          icon: Icons.warning_amber_rounded,
          title: activityTitle,
          message: l10n.progressAllExcludedBody,
          detailLine: l10n.progressExcludedDetailLine(
            AnalyticsL10n.formatIsoInt(series.incompleteOrBlockedCount),
            AnalyticsL10n.formatIsoInt(series.otherCohortMismatchCount),
            AnalyticsL10n.formatIsoInt(series.withheldInCohortCount),
          ),
        );

      case ProgressTrendState.metricMissingOrWithheld:
        final reasonSuffix =
            series.withheldReasonCode != null
                ? ' (${series.withheldReasonCode})'
                : '';
        return _NoticeStateCard(
          icon: Icons.info_outline_rounded,
          title: '$metricTitle · $unitLabel',
          message: '${l10n.progressMissingMetricBody}$reasonSuffix',
          detailLine:
              series.totalExcludedCount > 0
                  ? l10n.progressExcludedDetailLine(
                    AnalyticsL10n.formatIsoInt(series.incompleteOrBlockedCount),
                    AnalyticsL10n.formatIsoInt(series.otherCohortMismatchCount),
                    AnalyticsL10n.formatIsoInt(series.withheldInCohortCount),
                  )
                  : null,
        );

      case ProgressTrendState.noComparableSessions:
        final singlePoint = series.points.single;
        final valText = AnalyticsL10n.formatMetricObservation(
          l10n,
          singlePoint.observation,
        );
        final reasonCode =
            series.incomparabilityReasonCode ??
            AnalyticsConstants.cmpConfigSignatureMismatch;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _NoticeStateCard(
              icon: Icons.compare_arrows_rounded,
              title: '$metricTitle · $unitLabel',
              message: '${l10n.progressEmptyNoComparable} ($reasonCode)',
              detailLine: l10n.progressExcludedDetailLine(
                AnalyticsL10n.formatIsoInt(series.incompleteOrBlockedCount),
                AnalyticsL10n.formatIsoInt(series.otherCohortMismatchCount),
                AnalyticsL10n.formatIsoInt(series.withheldInCohortCount),
              ),
            ),
            const SizedBox(height: 12),
            _SinglePointSummaryCard(
              point: singlePoint,
              metricTitle: metricTitle,
              valueText: valText,
              metricDesc: metricDesc,
            ),
          ],
        );

      case ProgressTrendState.singleEligibleSession:
        final singlePoint = series.points.single;
        final valText = AnalyticsL10n.formatMetricObservation(
          l10n,
          singlePoint.observation,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _NoticeStateCard(
              icon: Icons.looks_one_outlined,
              title: '$metricTitle · $unitLabel',
              message: l10n.progressEmptySingleSession,
              detailLine:
                  series.totalExcludedCount > 0
                      ? l10n.progressExcludedDetailLine(
                        AnalyticsL10n.formatIsoInt(
                          series.incompleteOrBlockedCount,
                        ),
                        AnalyticsL10n.formatIsoInt(
                          series.otherCohortMismatchCount,
                        ),
                        AnalyticsL10n.formatIsoInt(
                          series.withheldInCohortCount,
                        ),
                      )
                      : null,
            ),
            const SizedBox(height: 12),
            _SinglePointSummaryCard(
              point: singlePoint,
              metricTitle: metricTitle,
              valueText: valText,
              metricDesc: metricDesc,
            ),
          ],
        );

      case ProgressTrendState.comparableTrendAvailable:
        final selectedPoint = series.points[selectedPointIndex];
        final latestText = AnalyticsL10n.formatMetricObservation(
          l10n,
          series.points.last.observation,
        );
        final selectedText = AnalyticsL10n.formatMetricObservation(
          l10n,
          selectedPoint.observation,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(metricTitle, style: theme.textTheme.titleLarge),
                        if (series.isExploratory)
                          StatusPill(
                            label: l10n.analyticsExploratoryTag,
                            isUpcoming: false,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$unitLabel · ${l10n.progressEligibleCount(AnalyticsL10n.formatIsoInt(series.points.length))}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: YaadashtColors.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(metricDesc, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 14),
                    TrendLineChart(
                      points: series.points,
                      unit: series.unit,
                      semanticSummary: l10n.progressChartSemanticsSummary(
                        activityTitle,
                        metricTitle,
                        AnalyticsL10n.formatIsoInt(series.points.length),
                        latestText,
                      ),
                      formatTick: (v) => AnalyticsL10n.formatIsoNum(v, decimals: 0),
                      selectedIndex: selectedPointIndex,
                      onSelectPoint: onSelectPoint,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      children: [
                        _LegendMarker(
                          isDiamond: false,
                          label: l10n.progressLegendIndependent,
                        ),
                        _LegendMarker(
                          isDiamond: true,
                          label: l10n.progressLegendCaveat,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Selected session inspection card
            Card(
              color: YaadashtColors.surfaceMuted.withValues(alpha: 0.65),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.progressSelectedPointTitle(AnalyticsL10n.formatIsoInt(selectedPoint.sequenceNumber))} · ${AnalyticsL10n.formatSessionTimestamp(selectedPoint.startedAtEpochMs)}',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${l10n.progressLatestSnapshotLabel}: $selectedText',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: YaadashtColors.primaryDark,
                      ),
                    ),
                    if (selectedPoint.assistedByCaregiver ||
                        selectedPoint.hasWarnings) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          if (selectedPoint.assistedByCaregiver)
                            StatusPill(
                              label: l10n.caregiverAssistedLabel,
                              isUpcoming: true,
                            ),
                          if (selectedPoint.hasWarnings)
                            StatusPill(
                              label: l10n.analyticsWarningsPresent,
                              isUpcoming: true,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Exclusions & M4 longitudinal caveats
            if (series.totalExcludedCount > 0 ||
                series.targetExplanations.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                color: YaadashtColors.warningBg.withValues(alpha: 0.6),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (series.totalExcludedCount > 0) ...[
                        Text(
                          l10n.progressExcludedDetailLine(
                            AnalyticsL10n.formatIsoInt(
                              series.incompleteOrBlockedCount,
                            ),
                            AnalyticsL10n.formatIsoInt(
                              series.otherCohortMismatchCount,
                            ),
                            AnalyticsL10n.formatIsoInt(
                              series.withheldInCohortCount,
                            ),
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: YaadashtColors.warningText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (series.targetExplanations.isNotEmpty)
                          const SizedBox(height: 6),
                      ],
                      for (final exp in series.targetExplanations) ...[
                        Text(
                          AnalyticsL10n.resolveExplanation(l10n, exp),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: YaadashtColors.warningText,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.progressObservationsListTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < series.points.length; i++) ...[
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => onSelectPoint(i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 4,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'S${AnalyticsL10n.formatIsoInt(series.points[i].sequenceNumber)} · ${AnalyticsL10n.formatSessionTimestamp(series.points[i].startedAtEpochMs)}',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                AnalyticsL10n.formatMetricObservation(
                                  l10n,
                                  series.points[i].observation,
                                ),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight:
                                      i == selectedPointIndex
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                  color: YaadashtColors.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (i < series.points.length - 1)
                        const Divider(height: 8),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
    }
  }
}

class _NoticeStateCard extends StatelessWidget {
  const _NoticeStateCard({
    required this.icon,
    required this.title,
    required this.message,
    this.detailLine,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? detailLine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: YaadashtColors.warningBg.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: YaadashtColors.warningText, size: 28),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              message,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: YaadashtColors.textPrimary,
              ),
            ),
            if (detailLine != null) ...[
              const SizedBox(height: 8),
              Text(
                detailLine!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: YaadashtColors.warningText,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SinglePointSummaryCard extends StatelessWidget {
  const _SinglePointSummaryCard({
    required this.point,
    required this.metricTitle,
    required this.valueText,
    required this.metricDesc,
  });

  final ProgressChartPoint point;
  final String metricTitle;
  final String valueText;
  final String metricDesc;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(metricTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(metricDesc, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 10),
            Text(
              '${l10n.progressLatestSnapshotLabel}: $valueText',
              style: theme.textTheme.titleMedium?.copyWith(
                color: YaadashtColors.primaryDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              AnalyticsL10n.formatSessionTimestamp(point.startedAtEpochMs),
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendMarker extends StatelessWidget {
  const _LegendMarker({required this.isDiamond, required this.label});

  final bool isDiamond;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isDiamond ? Icons.diamond_outlined : Icons.circle,
          size: 14,
          color:
              isDiamond
                  ? YaadashtColors.warningText
                  : YaadashtColors.primaryDark,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
