import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../shared/assessment_l10n_helper.dart';
import '../shared/assessment_models.dart';
import '../shared/everyday_object_graphic.dart';

/// Memory Activity M2: Visual Pair Association (Study board -> Flip -> Tap matching slot).
class MemoryPairMatchView extends StatefulWidget {
  const MemoryPairMatchView({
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
  State<MemoryPairMatchView> createState() => _MemoryPairMatchViewState();
}

class _MemoryPairMatchViewState extends State<MemoryPairMatchView> {
  bool _cardsFaceUp = true;
  Timer? _studyTimer;
  Timer? _windowTimer;
  bool _timedOut = false;

  late int _tier;
  late int _totalSlots;
  late int _cols;
  late int _studyMs;
  late Map<int, String> _slotAssignments;
  late String _targetObjectId;
  late int _targetSlotIndex;

  @override
  void initState() {
    super.initState();
    _initTrial();
  }

  @override
  void didUpdateWidget(covariant MemoryPairMatchView oldWidget) {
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
    _studyTimer?.cancel();
    _windowTimer?.cancel();
    _studyTimer = null;
    _windowTimer = null;
  }

  void _initTrial() {
    final p = widget.trial.payload;
    _tier = p['tier'] as int;
    _totalSlots = p['totalSlots'] as int;
    _cols = p['cols'] as int;
    _studyMs = p['studyMs'] as int;
    final rawMap = Map<String, dynamic>.from(p['slotAssignments'] as Map);
    _slotAssignments = {
      for (final e in rawMap.entries) int.parse(e.key): e.value as String,
    };
    _targetObjectId = p['targetObjectId'] as String;
    _targetSlotIndex = p['targetSlotIndex'] as int;

    _cardsFaceUp = true;
    _timedOut = false;

    _studyTimer = Timer(Duration(milliseconds: _studyMs), () {
      if (!mounted) return;
      setState(() => _cardsFaceUp = false);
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
  }

  void _handleTimeout() {
    if (!mounted || widget.locked || _timedOut) return;
    _timedOut = true;
    widget.onTimeout({
      'tier': _tier,
      'targetObjectId': _targetObjectId,
      'targetSlotIndex': _targetSlotIndex,
      'tappedSlotIndex': null,
      'slotAssignments': {
        for (final e in _slotAssignments.entries) e.key.toString(): e.value,
      },
      'activityVersion': widget.trial.payload['activityVersion'],
      'trialSeed': widget.trial.payload['trialSeed'],
      'timeoutReason': 'timeout_no_input',
    });
  }

  void _tapSlot(int slotIndex) {
    if (_cardsFaceUp || widget.locked || _timedOut) return;
    _windowTimer?.cancel();
    final isCorrect = slotIndex == _targetSlotIndex;
    widget.onSubmit(
      isCorrect: isCorrect,
      payload: {
        'tier': _tier,
        'targetObjectId': _targetObjectId,
        'targetSlotIndex': _targetSlotIndex,
        'tappedSlotIndex': slotIndex,
        'slotAssignments': {
          for (final e in _slotAssignments.entries) e.key.toString(): e.value,
        },
        'activityVersion': widget.trial.payload['activityVersion'],
        'trialSeed': widget.trial.payload['trialSeed'],
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final targetName = AssessmentL10n.objectLabel(l10n, _targetObjectId);
    final targetObj = EverydayObject.fromId(_targetObjectId);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_cardsFaceUp)
            Text(
              l10n.studyPhasePrompt,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            )
          else
            Card(
              color: YaadashtColors.primaryContainer.withValues(alpha: 0.5),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    EverydayObjectGraphic(object: targetObj, size: 38),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        l10n.pairMatchQuestion(targetName),
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                  ],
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
              childAspectRatio: 1.12,
              children: [
                for (var slot = 0; slot < _totalSlots; slot++)
                  _PairSlotCard(
                    slotIndex: slot,
                    faceUp: _cardsFaceUp,
                    assignedObjectId: _slotAssignments[slot],
                    onTap:
                        (_cardsFaceUp || widget.locked)
                            ? null
                            : () => _tapSlot(slot),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PairSlotCard extends StatelessWidget {
  const _PairSlotCard({
    required this.slotIndex,
    required this.faceUp,
    required this.assignedObjectId,
    this.onTap,
  });

  final int slotIndex;
  final bool faceUp;
  final String? assignedObjectId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final obj =
        assignedObjectId != null
            ? EverydayObject.fromId(assignedObjectId!)
            : null;
    final objectName =
        obj != null ? AssessmentL10n.objectLabel(l10n, obj.id) : null;
    final semanticLabel =
        faceUp && objectName != null
            ? '${l10n.pairCardBackSemantics(slotIndex + 1)}: $objectName'
            : l10n.pairCardBackSemantics(slotIndex + 1);

    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      child: Material(
        color:
            faceUp
                ? YaadashtColors.surface
                : YaadashtColors.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: ValueKey('pair_slot_$slotIndex'),
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 72, minHeight: 84),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color:
                    faceUp ? YaadashtColors.border : YaadashtColors.primaryDark,
                width: faceUp ? 1.5 : 1.8,
              ),
            ),
            child: Center(
              child:
                  faceUp
                      ? (obj != null
                          ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              EverydayObjectGraphic(object: obj, size: 42),
                              const SizedBox(height: 6),
                              Text(
                                objectName!,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          )
                          : const SizedBox.shrink())
                      : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.help_outline_rounded,
                            size: 30,
                            color: YaadashtColors.primaryDark,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${slotIndex + 1}',
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(
                              color: YaadashtColors.primaryDark,
                              fontWeight: FontWeight.w700,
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
