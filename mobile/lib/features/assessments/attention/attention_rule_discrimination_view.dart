import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../shared/assessment_l10n_helper.dart';
import '../shared/assessment_models.dart';

/// Attention Activity A2: Rule-Based Symbol-Digit Discrimination (forced 2-choice).
class AttentionRuleDiscriminationView extends StatefulWidget {
  const AttentionRuleDiscriminationView({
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
  State<AttentionRuleDiscriminationView> createState() =>
      _AttentionRuleDiscriminationViewState();
}

class _AttentionRuleDiscriminationViewState
    extends State<AttentionRuleDiscriminationView> {
  Timer? _windowTimer;
  bool _timedOut = false;

  late int _tier;
  late String _ruleType;
  late String _displayText;
  late bool _expectedMatch;

  @override
  void initState() {
    super.initState();
    _initTrial();
  }

  @override
  void didUpdateWidget(covariant AttentionRuleDiscriminationView oldWidget) {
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
    _ruleType = p['ruleType'] as String;
    _displayText = p['displayText'] as String;
    _expectedMatch = p['expectedMatch'] as bool;
    _timedOut = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onResponseReady();
      }
    });
    _windowTimer = Timer(
      Duration(milliseconds: widget.trial.responseWindowMs),
      _handleTimeout,
    );
  }

  void _handleTimeout() {
    if (!mounted || widget.locked || _timedOut) return;
    _timedOut = true;
    widget.onTimeout({
      'tier': _tier,
      'ruleType': _ruleType,
      'stimulusDisplay': _displayText,
      'expectedMatch': _expectedMatch,
      'userSelectedMatch': null,
      'timeoutReason': 'timeout_no_input',
    });
  }

  void _choose(bool selectedMatch) {
    if (widget.locked || _timedOut) return;
    _windowTimer?.cancel();
    widget.onSubmit(
      isCorrect: selectedMatch == _expectedMatch,
      payload: {
        'tier': _tier,
        'ruleType': _ruleType,
        'stimulusDisplay': _displayText,
        'expectedMatch': _expectedMatch,
        'userSelectedMatch': selectedMatch,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            color: YaadashtColors.secondaryContainer.withValues(alpha: 0.6),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                AssessmentL10n.ruleText(l10n, _ruleType),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 42,
                  horizontal: 20,
                ),
                child: Text(
                  _displayText,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 42,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  key: const ValueKey('rule_match_btn'),
                  onPressed: widget.locked ? null : () => _choose(true),
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: Text(l10n.matchAction),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('rule_different_btn'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: YaadashtColors.primaryDark,
                      width: 1.8,
                    ),
                    minimumSize: const Size(0, 56),
                  ),
                  onPressed: widget.locked ? null : () => _choose(false),
                  icon: const Icon(Icons.highlight_off_rounded),
                  label: Text(l10n.differentAction),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
