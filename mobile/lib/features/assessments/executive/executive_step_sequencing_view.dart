import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../shared/assessment_l10n_helper.dart';
import '../shared/assessment_models.dart';

/// Executive Activity E2: Rule-Constrained Sequential Planning (numeral + dot tiles).
class ExecutiveStepSequencingView extends StatefulWidget {
  const ExecutiveStepSequencingView({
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
  State<ExecutiveStepSequencingView> createState() =>
      _ExecutiveStepSequencingViewState();
}

class _ExecutiveStepSequencingViewState
    extends State<ExecutiveStepSequencingView> {
  final List<int> _selectedSequence = [];
  final List<int> _tapElapsedMs = [];
  final Stopwatch _trialTimer = Stopwatch();
  Timer? _windowTimer;
  bool _timedOut = false;

  late int _tier;
  late int _cols;
  late String _ruleType;
  late Map<int, int> _tilePositions;
  late Set<int> _distractorIds;
  late List<int> _expectedSequence;
  late int _maxUniqueSelections;

  @override
  void initState() {
    super.initState();
    _initTrial();
  }

  @override
  void didUpdateWidget(covariant ExecutiveStepSequencingView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trial.trialKey != widget.trial.trialKey ||
        oldWidget.resetToken != widget.resetToken) {
      _windowTimer?.cancel();
      _trialTimer.stop();
      _initTrial();
    }
  }

  @override
  void dispose() {
    _windowTimer?.cancel();
    _trialTimer.stop();
    super.dispose();
  }

  void _initTrial() {
    final p = widget.trial.payload;
    _tier = p['tier'] as int;
    _cols = p['cols'] as int;
    _ruleType = p['ruleType'] as String;
    final rawPos = Map<String, dynamic>.from(p['tilePositions'] as Map);
    _tilePositions = {
      for (final e in rawPos.entries) int.parse(e.key): e.value as int,
    };
    _distractorIds = Set<int>.from(p['distractorIds'] as List);
    _expectedSequence = List<int>.from(p['expectedSequence'] as List);
    _maxUniqueSelections = p['maxUniqueSelections'] as int;

    _selectedSequence.clear();
    _tapElapsedMs.clear();
    _timedOut = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _trialTimer
          ..reset()
          ..start();
        widget.onResponseReady();
      }
    });
    _windowTimer = Timer(
      Duration(milliseconds: widget.trial.responseWindowMs),
      _handleTimeout,
    );
  }

  Map<String, Object?> _buildPayload({String? timeoutReason}) {
    final len = _expectedSequence.length;
    final compareCount = math.min(_selectedSequence.length, len);
    var positionalMatchCount = 0;
    for (var i = 0; i < compareCount; i++) {
      if (_selectedSequence[i] == _expectedSequence[i]) {
        positionalMatchCount++;
      }
    }
    final positionalMatchRatio = len > 0 ? positionalMatchCount / len : 0.0;
    final distractorIntrusions =
        _selectedSequence.where(_distractorIds.contains).length;

    final int? firstResponseLatencyMs =
        _tapElapsedMs.isNotEmpty ? _tapElapsedMs.first : null;
    final interStepLatenciesMs = <int>[];
    for (var i = 1; i < _tapElapsedMs.length; i++) {
      interStepLatenciesMs.add(_tapElapsedMs[i] - _tapElapsedMs[i - 1]);
    }

    return {
      'tier': _tier,
      'ruleType': _ruleType,
      'tilePositions': {
        for (final e in _tilePositions.entries) e.key.toString(): e.value,
      },
      'distractorIds': _distractorIds.toList()..sort(),
      'expectedSequence': _expectedSequence,
      'selectedSequence': List<int>.from(_selectedSequence),
      'firstResponseLatencyMs': firstResponseLatencyMs,
      'interStepLatenciesMs': interStepLatenciesMs,
      'positionalMatchCount': positionalMatchCount,
      'positionalMatchRatio': positionalMatchRatio,
      'distractorIntrusionCount': distractorIntrusions,
      if (timeoutReason != null) 'timeoutReason': timeoutReason,
    };
  }

  void _handleTimeout() {
    if (!mounted || widget.locked || _timedOut) return;
    _timedOut = true;
    _trialTimer.stop();
    final reason =
        _selectedSequence.isEmpty
            ? 'timeout_no_input'
            : 'timeout_partial_sequence';
    widget.onTimeout(_buildPayload(timeoutReason: reason));
  }

  void _tapTile(int tileId) {
    if (widget.locked || _timedOut) return;
    // Duplicate-tap guard: already-selected tileId is ignored.
    if (_selectedSequence.contains(tileId)) return;
    if (_selectedSequence.length >= _maxUniqueSelections) return;

    setState(() {
      _selectedSequence.add(tileId);
      _tapElapsedMs.add(_trialTimer.elapsedMilliseconds);
    });

    if (_selectedSequence.length == _maxUniqueSelections) {
      _windowTimer?.cancel();
      _trialTimer.stop();
      final payload = _buildPayload();
      final posMatches = payload['positionalMatchCount'] as int;
      final isExact = posMatches == _expectedSequence.length;
      widget.onSubmit(isCorrect: isExact, payload: payload);
    }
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
            color: YaadashtColors.primaryContainer.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                AssessmentL10n.seqRuleText(l10n, _ruleType),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Directionality(
            textDirection: TextDirection.ltr,
            child: GridView.count(
              crossAxisCount: _cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.05,
              children: [
                for (var slot = 0; slot < _tilePositions.length; slot++)
                  _SeqTileCard(
                    tileId: _tilePositions[slot]!,
                    isDistractor: _distractorIds.contains(_tilePositions[slot]),
                    orderNumber:
                        _selectedSequence.indexOf(_tilePositions[slot]!) + 1,
                    onTap:
                        widget.locked
                            ? null
                            : () => _tapTile(_tilePositions[slot]!),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SeqTileCard extends StatelessWidget {
  const _SeqTileCard({
    required this.tileId,
    required this.isDistractor,
    required this.orderNumber,
    this.onTap,
  });

  final int tileId;
  final bool isDistractor;
  final int orderNumber; // 0 if not yet tapped
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isSelected = orderNumber > 0;
    final theme = Theme.of(context);

    return Semantics(
      button: onTap != null,
      selected: isSelected,
      label: '$tileId',
      child: Material(
        color:
            isSelected
                ? YaadashtColors.primaryContainer
                : (isDistractor
                    ? YaadashtColors.surfaceMuted
                    : YaadashtColors.surface),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: ValueKey('seq_tile_$tileId'),
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: CustomPaint(
            painter:
                isDistractor
                    ? _DashedBorderPainter(
                      color:
                          isSelected
                              ? YaadashtColors.primaryDark
                              : YaadashtColors.textSecondary,
                    )
                    : null,
            child: Container(
              constraints: const BoxConstraints(minWidth: 64, minHeight: 64),
              decoration:
                  isDistractor
                      ? null
                      : BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                              isSelected
                                  ? YaadashtColors.primary
                                  : YaadashtColors.primaryDark,
                          width: isSelected ? 2.6 : 2.0,
                        ),
                      ),
            padding: const EdgeInsets.all(10),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$tileId',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: YaadashtColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 4,
                        runSpacing: 4,
                        children: List.generate(
                          tileId,
                          (_) => Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  isDistractor
                                      ? YaadashtColors.textSecondary
                                      : YaadashtColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 13,
                      backgroundColor: YaadashtColors.primary,
                      foregroundColor: Colors.white,
                      child: Text(
                        '#$orderNumber',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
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

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(16),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      const dash = 9.0;
      const gap = 6.0;
      while (dist < metric.length) {
        final next = math.min(dist + dash, metric.length);
        canvas.drawPath(metric.extractPath(dist, next), paint);
        dist = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) => old.color != color;
}
