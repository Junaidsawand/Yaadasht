import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/widgets/research_disclaimer_banner.dart';
import '../../../shared/widgets/yaadasht_nav_card.dart';
import 'assessment_l10n_helper.dart';
import 'assessment_models.dart';

/// Displays all four cognitive screening domains (Memory, Attention, Executive, Visuospatial) and recovery banner.
class AssessmentCategoriesScreen extends ConsumerWidget {
  const AssessmentCategoriesScreen({super.key});

  Future<void> _startActivity(
    BuildContext context,
    WidgetRef ref,
    String activityCode,
  ) async {
    final l10n = AppLocalizations.of(context);
    final activeProfile = ref.read(activeProfileProvider);
    if (activeProfile == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.profileRequiredNotice)));
      context.push('/profiles');
      return;
    }

    final existing = await ref
        .read(assessmentRepositoryProvider)
        .getRecoverableSession(activeProfile.id);
    if (existing != null && context.mounted) {
      await ref
          .read(assessmentRepositoryProvider)
          .abandonSession(
            sessionId: existing.id,
            activeElapsedMs: existing.activeElapsedMs,
          );
      ref.invalidate(recoverableSessionProvider);
    }

    if (context.mounted) {
      context.push('/assessments/run/$activityCode');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final activeProfile = ref.watch(activeProfileProvider);
    final recoverableAsync = ref.watch(recoverableSessionProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.assessmentsTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (activeProfile == null) ...[
                    Card(
                      color: YaadashtColors.warningBg,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.profileRequiredNotice,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: YaadashtColors.warningText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            FilledButton.icon(
                              onPressed: () => context.push('/profiles'),
                              icon: const Icon(Icons.people_outline_rounded),
                              label: Text(l10n.navProfiles),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  recoverableAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (session) {
                      if (session == null) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _RecoverableSessionCard(session: session),
                      );
                    },
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: YaadashtColors.primaryContainer.withValues(
                        alpha: 0.45,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      l10n.assessmentsAllActiveNotice,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: YaadashtColors.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(l10n.domainMemoryTitle, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 10),
                  YaadashtNavCard(
                    icon: Icons.photo_library_outlined,
                    title: l10n.activityMemoryRecallTitle,
                    subtitle: l10n.activityMemoryRecallDesc,
                    statusLabel: l10n.statusReady,
                    isUpcoming: false,
                    onTap:
                        () => _startActivity(
                          context,
                          ref,
                          ActivityCodes.memoryObjectRecall,
                        ),
                  ),
                  const SizedBox(height: 12),
                  YaadashtNavCard(
                    icon: Icons.view_module_outlined,
                    title: l10n.activityMemoryPairTitle,
                    subtitle: l10n.activityMemoryPairDesc,
                    statusLabel: l10n.statusReady,
                    isUpcoming: false,
                    onTap:
                        () => _startActivity(
                          context,
                          ref,
                          ActivityCodes.memoryPairMatch,
                        ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.domainAttentionTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  YaadashtNavCard(
                    icon: Icons.center_focus_strong_outlined,
                    title: l10n.activityAttentionScanTitle,
                    subtitle: l10n.activityAttentionScanDesc,
                    statusLabel: l10n.statusReady,
                    isUpcoming: false,
                    onTap:
                        () => _startActivity(
                          context,
                          ref,
                          ActivityCodes.attentionTargetScan,
                        ),
                  ),
                  const SizedBox(height: 12),
                  YaadashtNavCard(
                    icon: Icons.rule_rounded,
                    title: l10n.activityAttentionRuleTitle,
                    subtitle: l10n.activityAttentionRuleDesc,
                    statusLabel: l10n.statusReady,
                    isUpcoming: false,
                    onTap:
                        () => _startActivity(
                          context,
                          ref,
                          ActivityCodes.attentionRuleDiscrimination,
                        ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.domainExecutiveTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  YaadashtNavCard(
                    icon: Icons.swap_horiz_rounded,
                    title: l10n.activityExecSwitchTitle,
                    subtitle: l10n.activityExecSwitchDesc,
                    statusLabel: l10n.statusReady,
                    isUpcoming: false,
                    onTap:
                        () => _startActivity(
                          context,
                          ref,
                          ActivityCodes.executiveCueSwitch,
                        ),
                  ),
                  const SizedBox(height: 12),
                  YaadashtNavCard(
                    icon: Icons.format_list_numbered_rounded,
                    title: l10n.activityExecSeqTitle,
                    subtitle: l10n.activityExecSeqDesc,
                    statusLabel: l10n.statusReady,
                    isUpcoming: false,
                    onTap:
                        () => _startActivity(
                          context,
                          ref,
                          ActivityCodes.executiveStepSequencing,
                        ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.domainVisuospatialTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  YaadashtNavCard(
                    icon: Icons.grid_on_rounded,
                    title: l10n.activityVisMatrixTitle,
                    subtitle: l10n.activityVisMatrixDesc,
                    statusLabel: l10n.statusReady,
                    isUpcoming: false,
                    onTap:
                        () => _startActivity(
                          context,
                          ref,
                          ActivityCodes.visuospatialPatternMatrix,
                        ),
                  ),
                  const SizedBox(height: 12),
                  YaadashtNavCard(
                    icon: Icons.rotate_right_rounded,
                    title: l10n.activityVisRotateTitle,
                    subtitle: l10n.activityVisRotateDesc,
                    statusLabel: l10n.statusReady,
                    isUpcoming: false,
                    onTap:
                        () => _startActivity(
                          context,
                          ref,
                          ActivityCodes.visuospatialMentalRotation,
                        ),
                  ),
                  const SizedBox(height: 16),
                  const ResearchDisclaimerBanner(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RecoverableSessionCard extends ConsumerWidget {
  const _RecoverableSessionCard({required this.session});

  final AssessmentSessionRecord session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    var totalTrials = 0;
    if (session.sessionPlanJson != null) {
      try {
        final decoded = jsonDecode(session.sessionPlanJson!) as Map<String, dynamic>;
        totalTrials = (decoded['trials'] as List).length;
      } catch (_) {}
    }

    return FutureBuilder<List<AssessmentResponseRecord>>(
      future: ref
          .read(assessmentRepositoryProvider)
          .getSessionResponses(session.id),
      builder: (context, snapshot) {
        final completed = snapshot.data?.length ?? 0;
        final activityTitle = AssessmentL10n.activityTitle(
          l10n,
          session.activityCode,
        );

        return Card(
          color: YaadashtColors.secondaryContainer.withValues(alpha: 0.7),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.resumeSessionBannerTitle,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.resumeSessionBannerBody(
                    activityTitle,
                    completed,
                    totalTrials,
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: YaadashtColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed:
                          () => context.push('/assessments/resume/${session.id}'),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(l10n.resumeAction),
                    ),
                    OutlinedButton(
                      onPressed: () async {
                        await ref
                            .read(assessmentRepositoryProvider)
                            .abandonSession(
                              sessionId: session.id,
                              activeElapsedMs: session.activeElapsedMs,
                            );
                        ref.invalidate(recoverableSessionProvider);
                        ref.invalidate(sessionCountProvider);
                        ref.invalidate(profileAnalysisProvider);
                      },
                      child: Text(l10n.discardAction),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
