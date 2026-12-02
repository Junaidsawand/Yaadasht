import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../shared/widgets/language_selector.dart';
import '../../shared/widgets/research_disclaimer_banner.dart';
import '../../shared/widgets/yaadasht_nav_card.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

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

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(
              Icons.psychology_alt_rounded,
              color: YaadashtColors.primary,
              size: 28,
            ),
            const SizedBox(width: 10),
            Text(l10n.appName),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.navSettings,
            icon: const Icon(Icons.settings_outlined, size: 28),
            onPressed: () => context.push('/settings'),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    activeProfile != null
                        ? l10n.dashboardWelcomeWithName(
                          activeProfile.displayName,
                        )
                        : l10n.dashboardWelcome,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.dashboardSubtitle,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: YaadashtColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ActiveProfileBanner(
                    activeProfileName: activeProfile?.displayName,
                    activeProfileRole:
                        activeProfile != null
                            ? _roleLabel(l10n, activeProfile.role)
                            : null,
                    onManageProfiles: () => context.push('/profiles'),
                    onCreateProfile: () => context.push('/profiles/new'),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.quickLanguageLabel,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          const LanguageSelector(compact: true),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  YaadashtNavCard(
                    icon: Icons.extension_rounded,
                    title: l10n.cardAssessmentsTitle,
                    subtitle: l10n.cardAssessmentsActiveSubtitle,
                    statusLabel: l10n.statusReady,
                    isUpcoming: false,
                    onTap: () => context.push('/assessments'),
                  ),
                  const SizedBox(height: 12),
                  YaadashtNavCard(
                    icon: Icons.history_rounded,
                    title: l10n.cardHistoryTitle,
                    subtitle: l10n.cardHistorySubtitle,
                    statusLabel: l10n.statusReady,
                    isUpcoming: false,
                    onTap: () => context.push('/history'),
                  ),
                  const SizedBox(height: 12),
                  YaadashtNavCard(
                    icon: Icons.insights_rounded,
                    title: l10n.analyticsDashboardTitle,
                    subtitle: l10n.cardProgressActiveSubtitle,
                    statusLabel: l10n.statusReady,
                    isUpcoming: false,
                    onTap: () => context.push('/analytics'),
                  ),
                  const SizedBox(height: 12),
                  YaadashtNavCard(
                    icon: Icons.picture_as_pdf_outlined,
                    title: l10n.cardReportsTitle,
                    subtitle: l10n.cardReportsSubtitle,
                    statusLabel: l10n.statusUpcoming,
                    isUpcoming: true,
                    onTap: () => context.push('/reports'),
                  ),
                  const SizedBox(height: 12),
                  YaadashtNavCard(
                    icon: Icons.people_outline_rounded,
                    title: l10n.cardProfilesTitle,
                    subtitle: l10n.cardProfilesSubtitle,
                    statusLabel: l10n.statusReady,
                    isUpcoming: false,
                    onTap: () => context.push('/profiles'),
                  ),
                  const SizedBox(height: 12),
                  YaadashtNavCard(
                    icon: Icons.tune_rounded,
                    title: l10n.cardSettingsTitle,
                    subtitle: l10n.cardSettingsSubtitle,
                    statusLabel: l10n.statusReady,
                    isUpcoming: false,
                    onTap: () => context.push('/settings'),
                  ),
                  const SizedBox(height: 18),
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

class _ActiveProfileBanner extends StatelessWidget {
  const _ActiveProfileBanner({
    required this.activeProfileName,
    required this.activeProfileRole,
    required this.onManageProfiles,
    required this.onCreateProfile,
  });

  final String? activeProfileName;
  final String? activeProfileRole;
  final VoidCallback onManageProfiles;
  final VoidCallback onCreateProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Card(
      color: YaadashtColors.primaryContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.activeProfileLabel,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: YaadashtColors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 6),
            if (activeProfileName != null) ...[
              Text(activeProfileName!, style: theme.textTheme.headlineSmall),
              if (activeProfileRole != null) ...[
                const SizedBox(height: 2),
                Text(activeProfileRole!, style: theme.textTheme.bodyMedium),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onManageProfiles,
                icon: const Icon(Icons.swap_horiz_rounded),
                label: Text(l10n.switchProfileAction),
              ),
            ] else ...[
              Text(l10n.noActiveProfile, style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                l10n.createOrSelectProfilePrompt,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: onCreateProfile,
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: Text(l10n.createProfileAction),
                  ),
                  OutlinedButton.icon(
                    onPressed: onManageProfiles,
                    icon: const Icon(Icons.people_outline_rounded),
                    label: Text(l10n.navProfiles),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
