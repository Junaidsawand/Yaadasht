import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../shared/assessment_models.dart';

/// Attention Activity A1: Selective Target Identification in a balanced spatial grid.
class AttentionTargetScanView extends StatefulWidget {
  const AttentionTargetScanView({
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
  State<AttentionTargetScanView> createState() =>
      _AttentionTargetScanViewState();
}

class _AttentionTargetScanViewState extends State<AttentionTargetScanView> {
  final Set<int> _selectedIndices = {};
  Timer? _windowTimer;
  bool _timedOut = false;

  late int _tier;
  late int _cols;
  late String _targetSymbolId;
  late List<int> _targetIndices;
  late List<String> _cells;

  @override
  void initState() {
    super.initState();
    _initTrial();
  }

  @override
  void didUpdateWidget(covariant AttentionTargetScanView oldWidget) {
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
    _cols = p['cols'] as int;
    _targetSymbolId = p['targetSymbolId'] as String;
    _targetIndices = List<int>.from(p['targetIndices'] as List);
    _cells = List<String>.from(p['cells'] as List);

    _selectedIndices.clear();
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

  Map<String, Object?> _buildPayload({String? timeoutReason}) {
    final targetSet = _targetIndices.toSet();
    final hits = _selectedIndices.where(targetSet.contains).length;
    final omissions = targetSet.length - hits;
    final commissionErrors =
        _selectedIndices.where((idx) => !targetSet.contains(idx)).length;
    final partialHitRatio = targetSet.isEmpty ? 0.0 : hits / targetSet.length;

    return {
      'tier': _tier,
      'targetSymbolId': _targetSymbolId,
      'targetCount': targetSet.length,
      'selectedCount': _selectedIndices.length,
      'targetIndices': _targetIndices,
      'selectedIndices': _selectedIndices.toList()..sort(),
      'hits': hits,
      'omissions': omissions,
      'commissionErrors': commissionErrors,
      'partialHitRatio': partialHitRatio,
      if (timeoutReason != null) 'timeoutReason': timeoutReason,
    };
  }

  void _handleTimeout() {
    if (!mounted || widget.locked || _timedOut) return;
    _timedOut = true;
    final reason =
        _selectedIndices.isEmpty ? 'timeout_no_input' : 'timeout_before_confirm';
    widget.onTimeout(_buildPayload(timeoutReason: reason));
  }

  void _confirm() {
    if (widget.locked || _timedOut) return;
    _windowTimer?.cancel();
    final payload = _buildPayload();
    final hits = payload['hits'] as int;
    final omissions = payload['omissions'] as int;
    final commissions = payload['commissionErrors'] as int;
    final isExact =
        hits == _targetIndices.length && omissions == 0 && commissions == 0;
    widget.onSubmit(isCorrect: isExact, payload: payload);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final targetSym = AttentionSymbol.fromId(_targetSymbolId);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            color: YaadashtColors.primaryContainer.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      l10n.attentionTargetLabel,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: YaadashtColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: YaadashtColors.primary),
                    ),
                    child: Icon(
                      targetSym.icon,
                      size: 34,
                      color: YaadashtColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Directionality(
            textDirection: TextDirection.ltr,
            child: GridView.count(
              crossAxisCount: _cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.05,
              children: [
                for (var idx = 0; idx < _cells.length; idx++)
                  _ScanCell(
                    index: idx,
                    symbol: AttentionSymbol.fromId(_cells[idx]),
                    selected: _selectedIndices.contains(idx),
                    onTap:
                        widget.locked
                            ? null
                            : () {
                              setState(() {
                                if (_selectedIndices.contains(idx)) {
                                  _selectedIndices.remove(idx);
                                } else {
                                  _selectedIndices.add(idx);
                                }
                              });
                            },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.selectedCountOnly(_selectedIndices.length),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: YaadashtColors.primaryDark,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed:
                (_selectedIndices.isEmpty || widget.locked) ? null : _confirm,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.confirmAction),
          ),
        ],
      ),
    );
  }
}

class _ScanCell extends StatelessWidget {
  const _ScanCell({
    required this.index,
    required this.symbol,
    required this.selected,
    this.onTap,
  });

  final int index;
  final AttentionSymbol symbol;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: '${symbol.id} ${index + 1}',
      child: Material(
        color:
            selected ? YaadashtColors.primaryContainer : YaadashtColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: ValueKey('scan_cell_$index'),
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? YaadashtColors.primaryDark : YaadashtColors.border,
                width: selected ? 2.6 : 1.4,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Icon(
                    symbol.icon,
                    size: 34,
                    color:
                        selected
                            ? YaadashtColors.primaryDark
                            : YaadashtColors.textPrimary,
                  ),
                ),
                if (selected)
                  const Positioned(
                    top: 0,
                    right: 0,
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 18,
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
