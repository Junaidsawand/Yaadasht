import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../shared/assessment_l10n_helper.dart';
import '../shared/assessment_models.dart';
import '../shared/everyday_object_graphic.dart';

enum _RecallStage { study, retention, recall }

/// Memory Activity M1: Everyday Object Recall (Study -> Retention -> Select -> Confirm).
class MemoryObjectRecallView extends StatefulWidget {
  const MemoryObjectRecallView({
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
  State<MemoryObjectRecallView> createState() => _MemoryObjectRecallViewState();
}

class _MemoryObjectRecallViewState extends State<MemoryObjectRecallView> {
  _RecallStage _stage = _RecallStage.study;
  final Set<String> _selectedIds = {};
  Timer? _phaseTimer;
  Timer? _windowTimer;
  bool _timedOut = false;

  late List<String> _targetIds;
  late List<String> _optionIds;
  late int _gridCols;
  late int _studyMs;
  late int _retentionMs;
  late int _tier;

  @override
  void initState() {
    super.initState();
    _initTrial();
  }

  @override
  void didUpdateWidget(covariant MemoryObjectRecallView oldWidget) {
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
    _targetIds = List<String>.from(p['targetIds'] as List);
    _optionIds = List<String>.from(p['optionIds'] as List);
    _gridCols = p['gridCols'] as int;
    _studyMs = p['studyMs'] as int;
    _retentionMs = p['retentionMs'] as int;
    _tier = p['tier'] as int;

    _selectedIds.clear();
    _stage = _RecallStage.study;
    _timedOut = false;

    _phaseTimer = Timer(Duration(milliseconds: _studyMs), () {
      if (!mounted) return;
      setState(() => _stage = _RecallStage.retention);
      _phaseTimer = Timer(Duration(milliseconds: _retentionMs), () {
        if (!mounted) return;
        setState(() => _stage = _RecallStage.recall);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            widget.onResponseReady();
          }
        });
        _windowTimer = Timer(
          Duration(milliseconds: widget.trial.responseWindowMs),
          _handleTimeout,
        );
      });
    });
  }

  Map<String, Object?> _buildMetricsPayload({String? timeoutReason}) {
    final targetSet = _targetIds.toSet();
    final hits = _selectedIds.where(targetSet.contains).length;
    final falsePositives = _selectedIds.where((id) => !targetSet.contains(id)).length;
    final omissions = targetSet.length - hits;
    final partialRatio =
        targetSet.isEmpty ? 0.0 : hits / targetSet.length;
    final netScore =
        targetSet.isEmpty
            ? 0.0
            : (hits - falsePositives).clamp(0, targetSet.length) /
                targetSet.length;

    return {
      'tier': _tier,
      'targetCount': targetSet.length,
      'selectedCount': _selectedIds.length,
      'targetIds': _targetIds,
      'selectedIds': _selectedIds.toList()..sort(),
      'hits': hits,
      'omissions': omissions,
      'falsePositives': falsePositives,
      'partialRecallRatio': partialRatio,
      'netRecallScore': netScore,
      if (timeoutReason != null) 'timeoutReason': timeoutReason,
    };
  }

  void _handleTimeout() {
    if (!mounted || widget.locked || _timedOut) return;
    _timedOut = true;
    final reason =
        _selectedIds.isEmpty ? 'timeout_no_input' : 'timeout_before_confirm';
    widget.onTimeout(_buildMetricsPayload(timeoutReason: reason));
  }

  void _confirmSelection() {
    if (widget.locked || _timedOut) return;
    _windowTimer?.cancel();
    final payload = _buildMetricsPayload();
    final hits = payload['hits'] as int;
    final falsePositives = payload['falsePositives'] as int;
    final omissions = payload['omissions'] as int;
    final isExactMatch =
        hits == _targetIds.length && falsePositives == 0 && omissions == 0;
    widget.onSubmit(isCorrect: isExactMatch, payload: payload);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (_stage == _RecallStage.study) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.studyPhasePrompt,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 18),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 14,
                runSpacing: 14,
                children: [
                  for (final id in _targetIds)
                    _ObjectTile(
                      object: EverydayObject.fromId(id),
                      label: AssessmentL10n.objectLabel(l10n, id),
                      selected: false,
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (_stage == _RecallStage.retention) {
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.recallSelectPrompt(_targetIds.length),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Directionality(
            textDirection: TextDirection.ltr,
            child: GridView.count(
              crossAxisCount: _gridCols > 2 ? 2 : _gridCols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.15,
              children: [
                for (final id in _optionIds)
                  _ObjectTile(
                    object: EverydayObject.fromId(id),
                    label: AssessmentL10n.objectLabel(l10n, id),
                    selected: _selectedIds.contains(id),
                    onTap:
                        widget.locked
                            ? null
                            : () {
                              setState(() {
                                if (_selectedIds.contains(id)) {
                                  _selectedIds.remove(id);
                                } else {
                                  _selectedIds.add(id);
                                }
                              });
                            },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.selectedCountProgress(_selectedIds.length, _targetIds.length),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: YaadashtColors.primaryDark,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed:
                (_selectedIds.isEmpty || widget.locked)
                    ? null
                    : _confirmSelection,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.confirmAction),
          ),
        ],
      ),
    );
  }
}

class _ObjectTile extends StatelessWidget {
  const _ObjectTile({
    required this.object,
    required this.label,
    required this.selected,
    this.onTap,
  });

  final EverydayObject object;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: label,
      child: Material(
        color:
            selected ? YaadashtColors.primaryContainer : YaadashtColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 120, minHeight: 100),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? YaadashtColors.primary : YaadashtColors.border,
                width: selected ? 2.6 : 1.4,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      EverydayObjectGraphic(object: object, size: 44),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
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
                      size: 22,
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
