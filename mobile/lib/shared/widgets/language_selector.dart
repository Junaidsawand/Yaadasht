import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/locale_support.dart';
import '../../core/providers/app_providers.dart';

/// Reusable accessible language switcher for English, Urdu, and Sindhi.
class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);
    final l10n = AppLocalizations.of(context);

    final options = [
      (code: AppLocaleCodes.english, label: l10n.languageEnglish),
      (code: AppLocaleCodes.urdu, label: l10n.languageUrdu),
      (code: AppLocaleCodes.sindhi, label: l10n.languageSindhi),
    ];

    if (compact) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final item in options)
            ChoiceChip(
              label: Text(item.label),
              selected: currentLocale.languageCode == item.code,
              onSelected: (_) {
                ref.read(localeProvider.notifier).setLocale(item.code);
              },
              selectedColor: YaadashtColors.primaryContainer,
              labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color:
                    currentLocale.languageCode == item.code
                        ? YaadashtColors.onPrimaryContainer
                        : YaadashtColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in options) ...[
          _LanguageOptionTile(
            label: item.label,
            selected: currentLocale.languageCode == item.code,
            onTap: () => ref.read(localeProvider.notifier).setLocale(item.code),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color:
          selected ? YaadashtColors.primaryContainer : YaadashtColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? YaadashtColors.primary : YaadashtColors.border,
              width: selected ? 2 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color:
                        selected
                            ? YaadashtColors.onPrimaryContainer
                            : YaadashtColors.textPrimary,
                  ),
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color:
                    selected
                        ? YaadashtColors.primary
                        : YaadashtColors.textSecondary,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
