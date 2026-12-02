import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../shared/assessment_models.dart';

/// Executive Activity E1: Alternating Cue-Rule Classification (Shape vs. Size).
class ExecutiveCueSwitchView extends StatefulWidget {
  const ExecutiveCueSwitchView({
    super.key,
    required this.trial,
    required this.resetToken,
    required this.locked,
    required this.onResponseReady,
    required this.onSubmit,
    required this.onTimeout,
  });

  final PlannedTrial trial;
  final int resetToken;
  final bool locked;
  final VoidCallback onResponseReady;
  final Future<void> Function({
    required bool isCorrect,
    required Map<String, Object?> payload,
  })
  onSubmit;
  final Future<void> Function(Map<String, Object?> payload) onTimeout;

  @override
  State<ExecutiveCueSwitchView> createState() => _ExecutiveCueSwitchViewState();
}

class _ExecutiveCueSwitchViewState extends State<ExecutiveCueSwitchView> {
  Timer? _windowTimer;
  bool _timedOut = false;

  late int _tier;
  late String _activeCue;
  String? _previousCue;
  late String _transitionType;
  bool? _isSwitchTrial;
  late String _stimulusShape;
  late String _stimulusSize;
  late String _expectedChoice;

  @override
  void initState() {
    super.initState();
    _initTrial();
  }

  @override
  void didUpdateWidget(covariant ExecutiveCueSwitchView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trial.trialKey != widget.trial.trialKey ||
        oldWidget.resetToken != widget.resetToken) {
      _windowTimer?.cancel();
      _initTrial();
    }
  }

  @override
  void dispose() {
    _windowTimer?.cancel();
    super.dispose();
  }

  void _initTrial() {
    final p = widget.trial.payload;
    _tier = p['tier'] as int;
    _activeCue = p['activeCue'] as String;
    _previousCue = p['previousCue'] as String?;
    _transitionType = p['transitionType'] as String;
    _isSwitchTrial = p['isSwitchTrial'] as bool?;
    _stimulusShape = p['stimulusShape'] as String;
    _stimulusSize = p['stimulusSize'] as String;
    _expectedChoice = p['expectedChoice'] as String;
    _timedOut = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onResponseReady();
    });
    _windowTimer = Timer(
      Duration(milliseconds: widget.trial.responseWindowMs),
      _handleTimeout,
    );
  }

  Map<String, Object?> _buildPayload({
    String? selectedChoice,
    String? timeoutReason,
  }) {
    return {
      'tier': _tier,
      'activeCue': _activeCue,
      'previousCue': _previousCue,
      'transitionType': _transitionType,
      'isSwitchTrial': _isSwitchTrial,
      'stimulusShape': _stimulusShape,
      'stimulusSize': _stimulusSize,
      'expectedChoice': _expectedChoice,
      'selectedChoice': selectedChoice,
      if (timeoutReason != null) 'timeoutReason': timeoutReason,
    };
  }

  void _handleTimeout() {
    if (!mounted || widget.locked || _timedOut) return;
    _timedOut = true;
    widget.onTimeout(_buildPayload(timeoutReason: 'timeout_no_input'));
  }

  void _choose(String choice) {
    if (widget.locked || _timedOut) return;
    _windowTimer?.cancel();
    widget.onSubmit(
      isCorrect: choice == _expectedChoice,
      payload: _buildPayload(selectedChoice: choice),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isShapeCue = _activeCue == 'shape';
    final cueLabel = isShapeCue ? l10n.cueShapeName : l10n.cueSizeName;
    final figureSize = _stimulusSize == 'large' ? 96.0 : 44.0;
    final isCircle = _stimulusShape == 'circle';

    final leftChoice = isShapeCue ? 'circle' : 'large';
    final rightChoice = isShapeCue ? 'square' : 'small';
    final leftLabel = isShapeCue ? l10n.choiceCircle : l10n.choiceLarge;
    final rightLabel = isShapeCue ? l10n.choiceSquare : l10n.choiceSmall;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            color:
                isShapeCue
                    ? YaadashtColors.primaryContainer.withValues(alpha: 0.65)
                    : YaadashtColors.secondaryContainer.withValues(alpha: 0.75),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isShapeCue
                        ? Icons.category_outlined
                        : Icons.photo_size_select_large_rounded,
                    color:
                        isShapeCue
                            ? YaadashtColors.primary
                            : YaadashtColors.secondary,
                    size: 28,
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      l10n.cueRuleLabel(cueLabel),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: Container(
                width: 148,
                height: 148,
                decoration: BoxDecoration(
                  color: YaadashtColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: YaadashtColors.border, width: 1.5),
                ),
                child: Center(
                  child: Container(
                    width: figureSize,
                    height: figureSize,
                    decoration: BoxDecoration(
                      color: YaadashtColors.primary,
                      shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
                      borderRadius: isCircle ? null : BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  key: ValueKey('cue_choice_$leftChoice'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 58)),
                  onPressed: widget.locked ? null : () => _choose(leftChoice),
                  child: Text(leftLabel),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: OutlinedButton(
                  key: ValueKey('cue_choice_$rightChoice'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: YaadashtColors.primaryDark,
                      width: 1.8,
                    ),
                    minimumSize: const Size(0, 58),
                  ),
                  onPressed: widget.locked ? null : () => _choose(rightChoice),
                  child: Text(rightLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
