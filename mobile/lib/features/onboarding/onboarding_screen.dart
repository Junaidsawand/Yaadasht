import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../shared/widgets/language_selector.dart';
import '../../shared/widgets/research_disclaimer_banner.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: YaadashtColors.primaryContainer,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.psychology_alt_rounded,
                        size: 46,
                        color: YaadashtColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.onboardingWelcomeTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.onboardingWelcomeSubtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: YaadashtColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: YaadashtColors.primaryContainer.withValues(
                        alpha: 0.55,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.offline_pin_rounded,
                          color: YaadashtColors.primary,
                          size: 26,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.onboardingOfflineNote,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: YaadashtColors.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(l10n.chooseLanguage, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  const LanguageSelector(),
                  const SizedBox(height: 12),
                  const ResearchDisclaimerBanner(),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: () async {
                      await ref
                          .read(onboardingCompletedProvider.notifier)
                          .markCompleted();
                      if (context.mounted) {
                        context.go('/dashboard');
                      }
                    },
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(l10n.getStarted),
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
