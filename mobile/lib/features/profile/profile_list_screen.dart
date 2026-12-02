import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/database/app_database.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/locale_support.dart';
import '../../core/providers/app_providers.dart';
import '../../shared/widgets/yaadasht_nav_card.dart';

class ProfileListScreen extends ConsumerWidget {
  const ProfileListScreen({super.key});

  String _roleLabel(AppLocalizations l10n, String role) {
    return switch (role) {
      'caregiver' => l10n.roleCaregiver,
      'researcher' => l10n.roleResearcher,
      _ => l10n.roleOlderAdult,
    };
  }

  String _localeLabel(AppLocalizations l10n, String code) {
    return switch (code) {
      AppLocaleCodes.urdu => l10n.languageUrdu,
      AppLocaleCodes.sindhi => l10n.languageSindhi,
      _ => l10n.languageEnglish,
    };
  }

  String? _ageLabel(AppLocalizations l10n, String? bracket) {
    return switch (bracket) {
      'under_60' => l10n.ageBracketUnder60,
      '60_69' => l10n.ageBracket60To69,
      '70_79' => l10n.ageBracket70To79,
      '80_plus' => l10n.ageBracket80Plus,
      _ => null,
    };
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    UserProfileRecord profile,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteProfileTitle),
          content: Text(l10n.deleteProfileMessage(profile.displayName)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancelAction),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: YaadashtColors.error,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.deleteAction),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await ref.read(profileRepositoryProvider).deleteProfile(profile.id);
    if (ref.read(activeProfileIdProvider) == profile.id) {
      await ref.read(activeProfileIdProvider.notifier).selectProfile(null);
    }

    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.profileDeletedMessage)));
    }
  }

  Future<void> _selectProfile(
    BuildContext context,
    WidgetRef ref,
    UserProfileRecord profile,
  ) async {
    final l10n = AppLocalizations.of(context);
    await ref.read(activeProfileIdProvider.notifier).selectProfile(profile.id);
    await ref.read(localeProvider.notifier).setLocale(profile.preferredLocale);
    await ref
        .read(largeTextProvider.notifier)
        .setEnabled(profile.largeTextEnabled);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileSelectedMessage(profile.displayName))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profilesAsync = ref.watch(profilesStreamProvider);
    final activeId = ref.watch(activeProfileIdProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profilesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/profiles/new'),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(l10n.createProfileAction),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: profilesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error:
                  (error, stack) => Padding(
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
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: () => ref.invalidate(profilesStreamProvider),
                          child: Text(l10n.retryAction),
                        ),
                      ],
                    ),
                  ),
              data: (profiles) {
                if (profiles.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.people_outline_rounded,
                          size: 64,
                          color: YaadashtColors.primary,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.profilesEmptyTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.profilesEmptyBody,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: YaadashtColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: () => context.push('/profiles/new'),
                          icon: const Icon(Icons.person_add_alt_1_rounded),
                          label: Text(l10n.createProfileAction),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: profiles.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final profile = profiles[index];
                    final isActive = profile.id == activeId;
                    final age = _ageLabel(l10n, profile.ageBracket);

                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color:
                              isActive
                                  ? YaadashtColors.primary
                                  : YaadashtColors.border,
                          width: isActive ? 2 : 1.2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor:
                                      isActive
                                          ? YaadashtColors.primary
                                          : YaadashtColors.primaryContainer,
                                  foregroundColor:
                                      isActive
                                          ? Colors.white
                                          : YaadashtColors.onPrimaryContainer,
                                  child: Text(
                                    profile.displayName.characters.first
                                        .toUpperCase(),
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color:
                                          isActive
                                              ? Colors.white
                                              : YaadashtColors
                                                  .onPrimaryContainer,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        profile.displayName,
                                        style: theme.textTheme.titleLarge,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        [
                                          _roleLabel(l10n, profile.role),
                                          if (age != null) age,
                                          _localeLabel(
                                            l10n,
                                            profile.preferredLocale,
                                          ),
                                        ].join(' • '),
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                if (isActive)
                                  StatusPill(label: l10n.activeBadge),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (!isActive)
                                  FilledButton.icon(
                                    onPressed:
                                        () => _selectProfile(
                                          context,
                                          ref,
                                          profile,
                                        ),
                                    icon: const Icon(
                                      Icons.check_circle_outline_rounded,
                                    ),
                                    label: Text(l10n.selectAction),
                                  ),
                                OutlinedButton.icon(
                                  onPressed:
                                      () => context.push(
                                        '/profiles/${profile.id}/edit',
                                      ),
                                  icon: const Icon(Icons.edit_outlined),
                                  label: Text(l10n.editAction),
                                ),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: YaadashtColors.error,
                                    side: const BorderSide(
                                      color: YaadashtColors.error,
                                    ),
                                  ),
                                  onPressed:
                                      () => _confirmDelete(
                                        context,
                                        ref,
                                        profile,
                                      ),
                                  icon: const Icon(Icons.delete_outline_rounded),
                                  label: Text(l10n.deleteAction),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
