import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../shared/widgets/yaadasht_nav_card.dart';
import '../visuospatial/visuospatial_mental_rotation_view.dart';
import '../visuospatial/visuospatial_trial_generator.dart';
import 'assessment_l10n_helper.dart';
import 'assessment_models.dart';
import 'everyday_object_graphic.dart';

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

  // Practice state
  String? _selectedId;
  int _ruleCheckIndex = 0;
  int _wrongAttempts = 0;
  final List<int> _seqPracticeSelected = [];
  Timer? _matrixPracticeTimer;
  bool _matrixPracticeStudying = true;
  final Set<int> _matrixPracticeSelected = {};

  @override
  void initState() {
    super.initState();
    if (widget.activityCode == ActivityCodes.visuospatialPatternMatrix) {
      _startMatrixPracticeStudy();
    }
  }

  void _startMatrixPracticeStudy() {
    _matrixPracticeTimer?.cancel();
    _matrixPracticeStudying = true;
    _matrixPracticeSelected.clear();
    _matrixPracticeTimer = Timer(const Duration(milliseconds: 4000), () {
      if (mounted) {
        setState(() => _matrixPracticeStudying = false);
      }
    });
  }

  @override
  void dispose() {
    _matrixPracticeTimer?.cancel();
    super.dispose();
  }

  void _submitPractice(bool isCorrect) {
    if (isCorrect) {
      if ((widget.activityCode == ActivityCodes.attentionRuleDiscrimination ||
              widget.activityCode == ActivityCodes.executiveCueSwitch) &&
          _ruleCheckIndex == 0) {
        setState(() {
          _ruleCheckIndex = 1;
          _wrongAttempts = 0;
          _showTryAgain = false;
        });
        return;
      }
      setState(() {
        _practicePassed = true;
        _wrongAttempts = 0;
        _showTryAgain = false;
      });
    } else {
      setState(() {
        _wrongAttempts++;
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
                      object: EverydayObject.cup,
                      label: l10n.objectCup,
                      selected: _selectedId == 'cup',
                      onTap: () => setState(() => _selectedId = 'cup'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PracticeTile(
                      icon: EverydayObject.key.icon,
                      object: EverydayObject.key,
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
                      object: EverydayObject.cup,
                      label: l10n.objectCup,
                      selected: false,
                      onTap: () => _submitPractice(true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PracticeTile(
                      icon: EverydayObject.book.icon,
                      object: EverydayObject.book,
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
      case ActivityCodes.attentionRuleDiscrimination:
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
      case ActivityCodes.executiveCueSwitch:
        final isFirst = _ruleCheckIndex == 0;
        final cueName = isFirst ? l10n.cueShapeName : l10n.cueSizeName;
        final leftChoice = isFirst ? 'circle' : 'large';
        final rightChoice = isFirst ? 'square' : 'small';
        final leftLabel = isFirst ? l10n.choiceCircle : l10n.choiceLarge;
        final rightLabel = isFirst ? l10n.choiceSquare : l10n.choiceSmall;
        final expectedChoice = isFirst ? 'circle' : 'small';
        final showGuidedHint = _wrongAttempts >= 2;
        final figureSize = isFirst ? 82.0 : 42.0;

        Widget buildCueButton(String choice, String label) {
          final highlighted = showGuidedHint && choice == expectedChoice;
          return Expanded(
            child: OutlinedButton(
              key: ValueKey('practice_cue_choice_$choice'),
              style:
                  highlighted
                      ? OutlinedButton.styleFrom(
                        backgroundColor: YaadashtColors.primaryContainer,
                        side: const BorderSide(
                          color: YaadashtColors.primary,
                          width: 2.5,
                        ),
                        minimumSize: const Size(0, 52),
                      )
                      : OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 52),
                      ),
              onPressed: () => _submitPractice(choice == expectedChoice),
              child: Text(label),
            ),
          );
        }

        practiceBody = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isFirst
                  ? l10n.practiceExecSwitchPrompt1
                  : l10n.practiceExecSwitchPrompt2,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                color:
                    isFirst
                        ? YaadashtColors.primaryContainer.withValues(alpha: 0.6)
                        : YaadashtColors.secondaryContainer.withValues(
                          alpha: 0.7,
                        ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                l10n.cueRuleLabel(cueName),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: YaadashtColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Container(
                      width: figureSize,
                      height: figureSize,
                      decoration: BoxDecoration(
                        color: YaadashtColors.primary,
                        shape: isFirst ? BoxShape.circle : BoxShape.rectangle,
                        borderRadius:
                            isFirst ? null : BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                buildCueButton(leftChoice, leftLabel),
                const SizedBox(width: 12),
                buildCueButton(rightChoice, rightLabel),
              ],
            ),
            if (showGuidedHint) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: YaadashtColors.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  l10n.practiceExecSwitchHint,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: YaadashtColors.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        );
      case ActivityCodes.executiveStepSequencing:
        const tiles = [2, 3, 1];
        practiceBody = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.practiceExecSeqPrompt,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  for (var idx = 0; idx < tiles.length; idx++) ...[
                    if (idx > 0) const SizedBox(width: 10),
                    Expanded(
                      child: Material(
                        color:
                            _seqPracticeSelected.contains(tiles[idx])
                                ? YaadashtColors.primaryContainer
                                : YaadashtColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          key: ValueKey('practice_seq_tile_${tiles[idx]}'),
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            final tapped = tiles[idx];
                            if (_seqPracticeSelected.contains(tapped)) return;
                            final expectedNext =
                                _seqPracticeSelected.length + 1;
                            if (tapped != expectedNext) {
                              setState(() => _seqPracticeSelected.clear());
                              _submitPractice(false);
                              return;
                            }
                            setState(() {
                              _seqPracticeSelected.add(tapped);
                              _showTryAgain = false;
                            });
                            if (_seqPracticeSelected.length == 3) {
                              _submitPractice(true);
                            }
                          },
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 72),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color:
                                    _seqPracticeSelected.contains(tiles[idx])
                                        ? YaadashtColors.primary
                                        : YaadashtColors.border,
                                width:
                                    _seqPracticeSelected.contains(tiles[idx])
                                        ? 2.2
                                        : 1.2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                '${tiles[idx]}',
                                style: theme.textTheme.headlineMedium,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      case ActivityCodes.visuospatialPatternMatrix:
        const practiceTargets = {0, 3};
        practiceBody = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _matrixPracticeStudying
                  ? l10n.practiceVisMatrixPrompt
                  : l10n.matrixSelectPrompt(2),
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Center(
              child: SizedBox(
                width: 176,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                    itemCount: 4,
                    itemBuilder: (context, cell) {
                      final active =
                          _matrixPracticeStudying
                              ? practiceTargets.contains(cell)
                              : _matrixPracticeSelected.contains(cell);
                      return Material(
                        color:
                            active
                                ? YaadashtColors.primary
                                : YaadashtColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          key: ValueKey('practice_matrix_cell_$cell'),
                          borderRadius: BorderRadius.circular(12),
                          onTap:
                              _matrixPracticeStudying
                                  ? null
                                  : () {
                                    setState(() {
                                      if (_matrixPracticeSelected.contains(
                                        cell,
                                      )) {
                                        _matrixPracticeSelected.remove(cell);
                                      } else {
                                        _matrixPracticeSelected.add(cell);
                                      }
                                    });
                                  },
                          child: Container(
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color:
                                    active
                                        ? YaadashtColors.primary
                                        : YaadashtColors.border,
                                width: active ? 2.2 : 1.2,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (!_matrixPracticeStudying)
              FilledButton(
                onPressed:
                    _matrixPracticeSelected.isEmpty
                        ? null
                        : () {
                          final ok =
                              _matrixPracticeSelected.length ==
                                  practiceTargets.length &&
                              _matrixPracticeSelected.containsAll(
                                practiceTargets,
                              );
                          if (!ok) {
                            setState(() => _matrixPracticeSelected.clear());
                          }
                          _submitPractice(ok);
                        },
                child: Text(l10n.confirmAction),
              ),
          ],
        );
      default:
        // ActivityCodes.visuospatialMentalRotation
        final spec = VisuospatialTrialGenerator.kFourBlockCatalog.first;
        final mirrored = VisuospatialTrialGenerator.transformCoords(
          coords: spec.referenceCoords,
          anchor: spec.referenceAnchor,
          angleDeg: 0,
          mirrored: true,
        );
        final rotated90 = VisuospatialTrialGenerator.transformCoords(
          coords: spec.referenceCoords,
          anchor: spec.referenceAnchor,
          angleDeg: 90,
          mirrored: false,
        );
        final options = [
          (coords: mirrored.coords, anchor: mirrored.anchor, isTarget: false),
          (coords: rotated90.coords, anchor: rotated90.anchor, isTarget: true),
          (
            coords: spec.structuralCoords,
            anchor: spec.structuralAnchor,
            isTarget: false,
          ),
        ];

        practiceBody = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.practiceVisRotatePrompt,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: YaadashtColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: YaadashtColors.primary,
                        width: 1.8,
                      ),
                    ),
                    child: CustomPaint(
                      painter: PolyominoPainter(
                        coords: spec.referenceCoords,
                        anchor: spec.referenceAnchor,
                        fillColor: YaadashtColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      for (var idx = 0; idx < options.length; idx++)
                        Material(
                          color: YaadashtColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            key: ValueKey('practice_rot_option_$idx'),
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => _submitPractice(options[idx].isTarget),
                            child: Container(
                              width: 88,
                              height: 88,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: YaadashtColors.border,
                                  width: 1.5,
                                ),
                              ),
                              child: CustomPaint(
                                painter: PolyominoPainter(
                                  coords: options[idx].coords,
                                  anchor: options[idx].anchor,
                                  fillColor: YaadashtColors.secondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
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
              Semantics(
                liveRegion: true,
                child: Container(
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
                ),
              )
            else ...[
              practiceBody,
              if (_showTryAgain) ...[
                const SizedBox(height: 10),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.practiceTryAgainFeedback,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: YaadashtColors.warningText,
                      fontWeight: FontWeight.w600,
                    ),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.practiceInstructionsHeading,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: YaadashtColors.primaryDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AssessmentL10n.activityInstructions(
                              l10n,
                              widget.activityCode,
                            ),
                            style: theme.textTheme.bodyLarge,
                          ),
                        ],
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
    this.object,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final EverydayObject? object;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color:
            selected ? YaadashtColors.primaryContainer : YaadashtColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 92),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? YaadashtColors.primary : YaadashtColors.border,
                width: selected ? 2.4 : 1.4,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (object != null)
                        EverydayObjectGraphic(object: object!, size: 42)
                      else
                        Icon(icon, size: 34, color: YaadashtColors.primary),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Positioned(
                    top: 0,
                    right: 0,
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 20,
                      color: YaadashtColors.primaryDark,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
