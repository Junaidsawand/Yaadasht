import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../shared/assessment_models.dart';

enum _MatrixStage { study, retention, recall }

/// Visuospatial Activity V1: Grid Pattern Matrix Recall (constant 4.0s study).
class VisuospatialPatternMatrixView extends StatefulWidget {
  const VisuospatialPatternMatrixView({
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
  State<VisuospatialPatternMatrixView> createState() =>
      _VisuospatialPatternMatrixViewState();
}

class _VisuospatialPatternMatrixViewState
    extends State<VisuospatialPatternMatrixView> {
  _MatrixStage _stage = _MatrixStage.study;
  final Set<int> _selectedCells = {};
  Timer? _phaseTimer;
  Timer? _windowTimer;
  bool _timedOut = false;

  late int _tier;
  late int _rows;
  late int _cols;
  late Set<int> _targetCells;
  late int _studyMs;
  late int _retentionMs;
  late bool _usedFallbackPattern;

  @override
  void initState() {
    super.initState();
    _initTrial();
  }

  @override
  void didUpdateWidget(covariant VisuospatialPatternMatrixView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trial.trialKey != widget.trial.trialKey ||
        oldWidget.resetToken != widget.resetToken) {
      _cancelTimers();
      _initTrial();
    }
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }

  void _cancelTimers() {
    _phaseTimer?.cancel();
    _windowTimer?.cancel();
    _phaseTimer = null;
    _windowTimer = null;
  }

  void _initTrial() {
    final p = widget.trial.payload;
    _tier = p['tier'] as int;
    _rows = p['rows'] as int;
    _cols = p['cols'] as int;
    _targetCells = Set<int>.from(p['targetCells'] as List);
    _studyMs = p['studyMs'] as int;
    _retentionMs = p['retentionMs'] as int;
    _usedFallbackPattern = p['usedFallbackPattern'] as bool? ?? false;

    _selectedCells.clear();
    _stage = _MatrixStage.study;
    _timedOut = false;

    _phaseTimer = Timer(Duration(milliseconds: _studyMs), () {
      if (!mounted) return;
      setState(() => _stage = _MatrixStage.retention);
      _phaseTimer = Timer(Duration(milliseconds: _retentionMs), () {
        if (!mounted) return;
        setState(() => _stage = _MatrixStage.recall);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onResponseReady();
        });
        _windowTimer = Timer(
          Duration(milliseconds: widget.trial.responseWindowMs),
          _handleTimeout,
        );
      });
    });
  }

  Map<String, Object?> _buildPayload({String? timeoutReason}) {
    final hits = _selectedCells.where(_targetCells.contains).length;
    final omissions = _targetCells.length - hits;
    final falseAlarms =
        _selectedCells.where((c) => !_targetCells.contains(c)).length;
    final unionSize = _targetCells.union(_selectedCells).length;
    final partialPatternRatio =
        _targetCells.isEmpty ? 0.0 : hits / _targetCells.length;
    final jaccardOverlap = unionSize == 0 ? 0.0 : hits / unionSize;

    return {
      'tier': _tier,
      'rows': _rows,
      'cols': _cols,
      'targetCount': _targetCells.length,
      'selectedCount': _selectedCells.length,
      'targetCells': _targetCells.toList()..sort(),
      'selectedCells': _selectedCells.toList()..sort(),
      'hits': hits,
      'omissions': omissions,
      'falseAlarms': falseAlarms,
      'partialPatternRatio': partialPatternRatio,
      'jaccardOverlap': jaccardOverlap,
      'usedFallbackPattern': _usedFallbackPattern,
      if (timeoutReason != null) 'timeoutReason': timeoutReason,
    };
  }

  void _handleTimeout() {
    if (!mounted || widget.locked || _timedOut) return;
    _timedOut = true;
    final reason =
        _selectedCells.isEmpty ? 'timeout_no_input' : 'timeout_before_confirm';
    widget.onTimeout(_buildPayload(timeoutReason: reason));
  }

  void _confirm() {
    if (widget.locked || _timedOut) return;
    _windowTimer?.cancel();
    final payload = _buildPayload();
    final hits = payload['hits'] as int;
    final omissions = payload['omissions'] as int;
    final falseAlarms = payload['falseAlarms'] as int;
    final isExact =
        hits == _targetCells.length && omissions == 0 && falseAlarms == 0;
    widget.onSubmit(isCorrect: isExact, payload: payload);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (_stage == _MatrixStage.retention) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.hourglass_top_rounded,
                size: 54,
                color: YaadashtColors.primary,
              ),
              const SizedBox(height: 14),
              Text(
                l10n.retentionPhasePrompt,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
            ],
          ),
        ),
      );
    }

    final isStudy = _stage == _MatrixStage.study;
    final totalCells = _rows * _cols;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isStudy
                ? l10n.studyPhasePrompt
                : l10n.matrixSelectPrompt(_targetCells.length),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 18),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: GridView.count(
                  crossAxisCount: _cols,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.0,
                  children: [
                    for (var idx = 0; idx < totalCells; idx++)
                      _MatrixCell(
                        index: idx,
                        active:
                            isStudy
                                ? _targetCells.contains(idx)
                                : _selectedCells.contains(idx),
                        onTap:
                            (isStudy || widget.locked)
                                ? null
                                : () {
                                  setState(() {
                                    if (_selectedCells.contains(idx)) {
                                      _selectedCells.remove(idx);
                                    } else {
                                      _selectedCells.add(idx);
                                    }
                                  });
                                },
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (!isStudy) ...[
            const SizedBox(height: 16),
            Text(
              l10n.selectedCountProgress(
                _selectedCells.length,
                _targetCells.length,
              ),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: YaadashtColors.primaryDark,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed:
                  (_selectedCells.isEmpty || widget.locked) ? null : _confirm,
              icon: const Icon(Icons.check_rounded),
              label: Text(l10n.confirmAction),
            ),
          ],
        ],
      ),
    );
  }
}

class _MatrixCell extends StatelessWidget {
  const _MatrixCell({required this.index, required this.active, this.onTap});

  final int index;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      selected: active,
      label: '${index + 1}',
      child: Material(
        color: active ? YaadashtColors.primary : YaadashtColors.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: ValueKey('matrix_cell_$index'),
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    active ? YaadashtColors.primaryDark : YaadashtColors.border,
                width: active ? 2.4 : 1.5,
              ),
            ),
            child:
                active
                    ? const Center(
                      child: Icon(
                        Icons.diamond_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    )
                    : null,
          ),
        ),
      ),
    );
  }
}
