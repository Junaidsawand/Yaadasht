import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../shared/widgets/language_selector.dart';
import '../../shared/widgets/research_disclaimer_banner.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final largeText = ref.watch(largeTextProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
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
                    l10n.settingsLanguageSection,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  const LanguageSelector(),
                  const SizedBox(height: 16),
                  Text(
                    l10n.settingsAccessibilitySection,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: SwitchListTile(
                      title: Text(
                        l10n.settingsLargeTextToggle,
                        style: theme.textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        l10n.settingsLargeTextSubtitle,
                        style: theme.textTheme.bodyMedium,
                      ),
                      value: largeText,
                      onChanged: (value) {
                        ref.read(largeTextProvider.notifier).setEnabled(value);
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.settingsPrivacySection,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        l10n.settingsPrivacyBody,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const ResearchDisclaimerBanner(),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/onboarding'),
                    icon: const Icon(Icons.info_outline_rounded),
                    label: Text(l10n.settingsRevisitOnboarding),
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
