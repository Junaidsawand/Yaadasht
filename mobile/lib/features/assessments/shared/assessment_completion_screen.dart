import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/database/assessment_repository.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../shared/widgets/research_disclaimer_banner.dart';
import 'assessment_l10n_helper.dart';

/// Displays descriptive, non-diagnostic performance summary after session completion.
class AssessmentCompletionScreen extends StatelessWidget {
  const AssessmentCompletionScreen({super.key, required this.bundle});

  final SessionCompletionBundle bundle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final features = bundle.features;
    final analysis = bundle.analysis;

    Map<String, dynamic>? decoded;
    try {
      final raw = jsonDecode(analysis.explanationJson);
      if (raw is Map<String, dynamic>) {
        decoded = raw;
      }
    } catch (_) {}

    double? numField(String key) {
      final v = decoded?[key];
      return v is num ? v.toDouble() : null;
    }

    int? intField(String key) {
      final v = decoded?[key];
      return v is num ? v.toInt() : null;
    }

    final partialPct = numField('meanPartialRecallPct');
    final hasSwitchCost = decoded?.containsKey('exploratorySwitchCostRtMs') ?? false;
    final switchCostMs = numField('exploratorySwitchCostRtMs');
    final hasPositionalMatch = decoded?.containsKey('meanPositionalMatchPct') ?? false;
    final positionalMatchPct = numField('meanPositionalMatchPct');
    final firstLatencyMs = numField('meanFirstResponseLatencyMs');
    final hasPatternOverlap = decoded?.containsKey('meanPartialPatternPct') ?? false;
    final patternOverlapPct = numField('meanPartialPatternPct');
    final hasMirrorErrors = decoded?.containsKey('mirrorErrorCount') ?? false;
    final mirrorErrorCount = intField('mirrorErrorCount');
    final disparityAvailable = decoded?['angleDisparityMetricsAvailable'] == true;
    final disparityDeltaMs = numField('exploratoryDisparityDeltaMs');

    final hasTimedRts = features.validTimedResponseCount > 0;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.completionTitle),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    color: YaadashtColors.primaryContainer.withValues(
                      alpha: 0.45,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.task_alt_rounded,
                            size: 56,
                            color: YaadashtColors.primary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            AssessmentL10n.activityTitle(
                              l10n,
                              bundle.session.activityCode,
                            ),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.completionSubtitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            AssessmentL10n.summaryBandText(
                              l10n,
                              analysis.summaryBand,
                            ),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: YaadashtColors.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _MetricRow(
                            label: l10n.metricAccuracy,
                            value: '${features.accuracyPct.toStringAsFixed(1)}%',
                          ),
                          if (partialPct != null)
                            _MetricRow(
                              label: l10n.metricPartialRecall,
                              value: '${partialPct.toStringAsFixed(1)}%',
                            ),
                          if (hasSwitchCost)
                            _MetricRow(
                              label: l10n.metricSwitchCost,
                              value:
                                  switchCostMs != null
                                      ? l10n.millisecondsUnit(
                                        switchCostMs.toStringAsFixed(0),
                                      )
                                      : l10n.metricNotEnoughComparable,
                            ),
                          if (hasPositionalMatch && positionalMatchPct != null)
                            _MetricRow(
                              label: l10n.metricPositionalMatch,
                              value:
                                  '${positionalMatchPct.toStringAsFixed(1)}%',
                            ),
                          if (hasPositionalMatch)
                            _MetricRow(
                              label: l10n.metricFirstResponseLatency,
                              value:
                                  firstLatencyMs != null
                                      ? l10n.millisecondsUnit(
                                        firstLatencyMs.toStringAsFixed(0),
                                      )
                                      : l10n.metricsNotAvailableRt,
                            ),
                          if (hasPatternOverlap && patternOverlapPct != null)
                            _MetricRow(
                              label: l10n.metricPatternOverlap,
                              value:
                                  '${patternOverlapPct.toStringAsFixed(1)}%',
                            ),
                          if (hasMirrorErrors && mirrorErrorCount != null) ...[
                            _MetricRow(
                              label: l10n.metricMirrorErrors,
                              value: '$mirrorErrorCount',
                            ),
                            _MetricRow(
                              label: l10n.metricAngleDisparityDelta,
                              value:
                                  (disparityAvailable &&
                                          disparityDeltaMs != null)
                                      ? l10n.millisecondsUnit(
                                        disparityDeltaMs.toStringAsFixed(0),
                                      )
                                      : l10n.metricNotEnoughComparable,
                            ),
                          ],
                          _MetricRow(
                            label: l10n.metricCorrectTrials,
                            value: '${features.correctCount}',
                          ),
                          _MetricRow(
                            label: l10n.metricIncorrectTrials,
                            value: '${features.incorrectCount}',
                          ),
                          _MetricRow(
                            label: l10n.metricMissedTrials,
                            value: '${features.missedCount}',
                          ),
                          _MetricRow(
                            label: l10n.metricValidTimed,
                            value: '${features.validTimedResponseCount}',
                          ),
                          _MetricRow(
                            label: l10n.metricMeanRt,
                            value:
                                hasTimedRts
                                    ? l10n.millisecondsUnit(
                                      features.meanRtMs.toStringAsFixed(0),
                                    )
                                    : l10n.metricsNotAvailableRt,
                          ),
                          _MetricRow(
                            label: l10n.metricMedianRt,
                            value:
                                hasTimedRts
                                    ? l10n.millisecondsUnit(
                                      features.medianRtMs.toStringAsFixed(0),
                                    )
                                    : l10n.metricsNotAvailableRt,
                          ),
                          _MetricRow(
                            label: l10n.metricRtStd,
                            value:
                                features.validTimedResponseCount >= 2
                                    ? l10n.millisecondsUnit(
                                      features.rtStdMs.toStringAsFixed(0),
                                    )
                                    : '—',
                          ),
                          _MetricRow(
                            label: l10n.metricConsistency,
                            value:
                                '${features.responseConsistencyIndex.toStringAsFixed(1)} / 100',
                          ),
                          _MetricRow(
                            label: l10n.metricDuration,
                            value: l10n.secondsUnit(
                              (features.completionTimeMs / 1000.0)
                                  .toStringAsFixed(1),
                            ),
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const ResearchDisclaimerBanner(),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => context.go('/assessments'),
                    icon: const Icon(Icons.extension_rounded),
                    label: Text(l10n.backToActivitiesAction),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/dashboard'),
                    icon: const Icon(Icons.home_outlined),
                    label: Text(l10n.backToDashboardAction),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: YaadashtColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isLast) const Divider(height: 1),
      ],
    );
  }
}
