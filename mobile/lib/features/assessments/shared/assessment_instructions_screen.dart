import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../shared/widgets/yaadasht_nav_card.dart';
import 'assessment_l10n_helper.dart';
import 'assessment_models.dart';

/// Displays localized instructions and an ungraded practice / comprehension check.
class AssessmentInstructionsScreen extends StatefulWidget {
  const AssessmentInstructionsScreen({
    super.key,
    required this.activityCode,
    required this.onBeginActivity,
  });

  final String activityCode;
  final Future<void> Function(bool assistedByCaregiver) onBeginActivity;

  @override
  State<AssessmentInstructionsScreen> createState() =>
      _AssessmentInstructionsScreenState();
}

class _AssessmentInstructionsScreenState
    extends State<AssessmentInstructionsScreen> {
  bool _practicePassed = false;
  bool _showTryAgain = false;
  bool _assistedByCaregiver = false;
  bool _starting = false;

  // Practice state for M1/A1/A2
  String? _selectedId;
  int _ruleCheckIndex = 0;

  void _submitPractice(bool isCorrect) {
    if (isCorrect) {
      if (widget.activityCode == ActivityCodes.attentionRuleDiscrimination &&
          _ruleCheckIndex == 0) {
        setState(() {
          _ruleCheckIndex = 1;
          _showTryAgain = false;
        });
        return;
      }
      setState(() {
        _practicePassed = true;
        _showTryAgain = false;
      });
    } else {
      setState(() {
        _showTryAgain = true;
      });
    }
  }

  Widget _buildPracticeCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final Widget practiceBody;
    switch (widget.activityCode) {
      case ActivityCodes.memoryObjectRecall:
        practiceBody = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.practiceMemoryRecallPrompt,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  Expanded(
                    child: _PracticeTile(
                      icon: EverydayObject.cup.icon,
                      label: l10n.objectCup,
                      selected: _selectedId == 'cup',
                      onTap: () => setState(() => _selectedId = 'cup'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PracticeTile(
                      icon: EverydayObject.key.icon,
                      label: l10n.objectKey,
                      selected: _selectedId == 'key',
                      onTap: () => setState(() => _selectedId = 'key'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed:
                  _selectedId == null
                      ? null
                      : () => _submitPractice(_selectedId == 'cup'),
              child: Text(l10n.confirmAction),
            ),
          ],
        );
      case ActivityCodes.memoryPairMatch:
        practiceBody = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.practiceMemoryPairPrompt,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  Expanded(
                    child: _PracticeTile(
                      icon: EverydayObject.cup.icon,
                      label: l10n.objectCup,
                      selected: false,
                      onTap: () => _submitPractice(true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PracticeTile(
                      icon: EverydayObject.book.icon,
                      label: l10n.objectBook,
                      selected: false,
                      onTap: () => _submitPractice(false),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      case ActivityCodes.attentionTargetScan:
        practiceBody = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.practiceAttentionScanPrompt,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  Expanded(
                    child: _PracticeTile(
                      icon: AttentionSymbol.star.icon,
                      label: '★',
                      selected: _selectedId == 'star',
                      onTap: () => setState(() => _selectedId = 'star'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PracticeTile(
                      icon: AttentionSymbol.circle.icon,
                      label: '◯',
                      selected: _selectedId == 'circle',
                      onTap: () => setState(() => _selectedId = 'circle'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed:
                  _selectedId == null
                      ? null
                      : () => _submitPractice(_selectedId == 'star'),
              child: Text(l10n.confirmAction),
            ),
          ],
        );
      default:
        final isFirst = _ruleCheckIndex == 0;
        practiceBody = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isFirst
                  ? l10n.practiceAttentionRulePrompt1
                  : l10n.practiceAttentionRulePrompt2,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: YaadashtColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  isFirst ? '5' : '3  |  7',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _submitPractice(isFirst),
                    child: Text(l10n.matchAction),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _submitPractice(!isFirst),
                    child: Text(l10n.differentAction),
                  ),
                ),
              ],
            ),
          ],
        );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                StatusPill(
                  label:
                      widget.activityCode ==
                              ActivityCodes.attentionRuleDiscrimination
                          ? l10n.practiceAttentionRuleTitle
                          : l10n.practiceBannerTitle,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_practicePassed)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: YaadashtColors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: YaadashtColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.practiceCorrectFeedback,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: YaadashtColors.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              practiceBody,
              if (_showTryAgain) ...[
                const SizedBox(height: 10),
                Text(
                  l10n.practiceTryAgainFeedback,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: YaadashtColors.warningText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(AssessmentL10n.activityTitle(l10n, widget.activityCode)),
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
                      padding: const EdgeInsets.all(18),
                      child: Text(
                        AssessmentL10n.activityInstructions(
                          l10n,
                          widget.activityCode,
                        ),
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPracticeCard(context),
                  const SizedBox(height: 14),
                  Card(
                    child: SwitchListTile(
                      title: Text(
                        l10n.caregiverAssistedLabel,
                        style: theme.textTheme.titleMedium,
                      ),
                      value: _assistedByCaregiver,
                      onChanged:
                          (v) => setState(() => _assistedByCaregiver = v),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed:
                        (!_practicePassed || _starting)
                            ? null
                            : () async {
                              setState(() => _starting = true);
                              await widget.onBeginActivity(
                                _assistedByCaregiver,
                              );
                            },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(l10n.beginScoredTrialsAction),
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

class _PracticeTile extends StatelessWidget {
  const _PracticeTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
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
          constraints: const BoxConstraints(minHeight: 88),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? YaadashtColors.primary : YaadashtColors.border,
              width: selected ? 2.2 : 1.2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 34, color: YaadashtColors.primary),
              const SizedBox(height: 6),
              Text(label, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}
