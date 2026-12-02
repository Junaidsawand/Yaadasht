import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/l10n/app_localizations.dart';

/// Displays the mandatory non-diagnostic research prototype disclaimer.
class ResearchDisclaimerBanner extends StatelessWidget {
  const ResearchDisclaimerBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: YaadashtColors.secondaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: YaadashtColors.secondary.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: YaadashtColors.secondary,
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.researchDisclaimerTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: YaadashtColors.secondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.researchDisclaimerBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: YaadashtColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
