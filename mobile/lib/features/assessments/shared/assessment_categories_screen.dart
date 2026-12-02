import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../shared/widgets/research_disclaimer_banner.dart';
import '../../../shared/widgets/yaadasht_nav_card.dart';

/// Displays the four planned cognitive screening domains without fake active buttons.
class AssessmentCategoriesScreen extends StatelessWidget {
  const AssessmentCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final domains = [
      (
        icon: Icons.photo_library_outlined,
        title: l10n.domainMemoryTitle,
        desc: l10n.domainMemoryDesc,
        badge: l10n.milestone2Badge,
      ),
      (
        icon: Icons.center_focus_strong_outlined,
        title: l10n.domainAttentionTitle,
        desc: l10n.domainAttentionDesc,
        badge: l10n.milestone2Badge,
      ),
      (
        icon: Icons.account_tree_outlined,
        title: l10n.domainExecutiveTitle,
        desc: l10n.domainExecutiveDesc,
        badge: l10n.milestone3Badge,
      ),
      (
        icon: Icons.grid_view_rounded,
        title: l10n.domainVisuospatialTitle,
        desc: l10n.domainVisuospatialDesc,
        badge: l10n.milestone3Badge,
      ),
    ];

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
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: YaadashtColors.warningBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: YaadashtColors.warningBorder.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          color: YaadashtColors.warningText,
                          size: 26,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.assessmentsNotice,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: YaadashtColors.warningText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final domain in domains) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: YaadashtColors.surfaceMuted,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                domain.icon,
                                size: 28,
                                color: YaadashtColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    domain.title,
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 6),
                                  StatusPill(
                                    label: domain.badge,
                                    isUpcoming: true,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    domain.desc,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 6),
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
