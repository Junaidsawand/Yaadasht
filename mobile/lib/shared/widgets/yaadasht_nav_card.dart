import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Status badge to clearly differentiate active vs upcoming features.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.isUpcoming = false,
  });

  final String label;
  final bool isUpcoming;

  @override
  Widget build(BuildContext context) {
    final bg =
        isUpcoming ? YaadashtColors.warningBg : YaadashtColors.primaryContainer;
    final fg =
        isUpcoming
            ? YaadashtColors.warningText
            : YaadashtColors.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: fg,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Accessible card action tile with generous tap target and clear status badge.
class YaadashtNavCard extends StatelessWidget {
  const YaadashtNavCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.statusLabel,
    this.isUpcoming = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? statusLabel;
  final bool isUpcoming;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color:
                      isUpcoming
                          ? YaadashtColors.surfaceMuted
                          : YaadashtColors.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color:
                      isUpcoming
                          ? YaadashtColors.textSecondary
                          : YaadashtColors.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(title, style: theme.textTheme.titleLarge),
                        ),
                      ],
                    ),
                    if (statusLabel != null) ...[
                      const SizedBox(height: 6),
                      StatusPill(label: statusLabel!, isUpcoming: isUpcoming),
                    ],
                    const SizedBox(height: 6),
                    Text(subtitle, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: YaadashtColors.textSecondary,
                  size: 28,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
