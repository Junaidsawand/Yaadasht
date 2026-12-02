import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../shared/assessment_models.dart';
import 'visuospatial_trial_generator.dart';

/// Visuospatial Activity V2: 2D Polyomino Mental Rotation & Mirror Discrimination.
class VisuospatialMentalRotationView extends StatefulWidget {
  const VisuospatialMentalRotationView({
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
  State<VisuospatialMentalRotationView> createState() =>
      _VisuospatialMentalRotationViewState();
}

class _VisuospatialMentalRotationViewState
    extends State<VisuospatialMentalRotationView> {
  Timer? _windowTimer;
  bool _timedOut = false;

  late int _tier;
  late int _complexityBlocks;
  late String _shapeId;
  late int _rotationAngleDeg;
  late int _angularDisparityDeg;
  late int _expectedOptionIndex;
  late List<GridPoint> _refCoords;
  late GridPoint _refAnchor;
  late List<Map<String, dynamic>> _options;

  @override
  void initState() {
    super.initState();
    _initTrial();
  }

  @override
  void didUpdateWidget(covariant VisuospatialMentalRotationView oldWidget) {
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

  List<GridPoint> _decodeCoords(List<dynamic> raw) =>
      raw
          .map((e) => (x: (e as Map)['x'] as int, y: e['y'] as int))
          .toList();

  GridPoint _decodePoint(Map<String, dynamic> raw) =>
      (x: raw['x'] as int, y: raw['y'] as int);

  void _initTrial() {
    final p = widget.trial.payload;
    _tier = p['tier'] as int;
    _complexityBlocks = p['complexityBlocks'] as int;
    _shapeId = p['shapeId'] as String;
    _rotationAngleDeg = p['rotationAngleDeg'] as int;
    _angularDisparityDeg = p['angularDisparityDeg'] as int;
    _expectedOptionIndex = p['expectedOptionIndex'] as int;
    _refCoords = _decodeCoords(p['referenceCoords'] as List);
    _refAnchor = _decodePoint(
      Map<String, dynamic>.from(p['referenceAnchor'] as Map),
    );
    _options =
        (p['options'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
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
    int? selectedOptionIndex,
    String? selectedRole,
    String? timeoutReason,
  }) {
    return {
      'tier': _tier,
      'complexityBlocks': _complexityBlocks,
      'shapeId': _shapeId,
      'rotationAngleDeg': _rotationAngleDeg,
      'angularDisparityDeg': _angularDisparityDeg,
      'expectedOptionIndex': _expectedOptionIndex,
      'selectedOptionIndex': selectedOptionIndex,
      'selectedRole': selectedRole,
      'pickedMirrorError': selectedRole == 'mirror',
      if (timeoutReason != null) 'timeoutReason': timeoutReason,
    };
  }

  void _handleTimeout() {
    if (!mounted || widget.locked || _timedOut) return;
    _timedOut = true;
    widget.onTimeout(_buildPayload(timeoutReason: 'timeout_no_input'));
  }

  void _selectOption(int index) {
    if (widget.locked || _timedOut) return;
    _windowTimer?.cancel();
    final role = _options[index]['role'] as String;
    widget.onSubmit(
      isCorrect: index == _expectedOptionIndex,
      payload: _buildPayload(
        selectedOptionIndex: index,
        selectedRole: role,
      ),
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
          Text(
            l10n.rotationQuestionPrompt,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              children: [
                Card(
                  color: YaadashtColors.primaryContainer.withValues(alpha: 0.35),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: 140,
                      height: 140,
                      child: CustomPaint(
                        painter: PolyominoPainter(
                          coords: _refCoords,
                          anchor: _refAnchor,
                          fillColor: YaadashtColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (var idx = 0; idx < _options.length; idx++)
                      Semantics(
                        button: !widget.locked,
                        label: '${idx + 1}',
                        child: Material(
                          color: YaadashtColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            key: ValueKey('vis_rot_option_$idx'),
                            borderRadius: BorderRadius.circular(16),
                            onTap:
                                widget.locked ? null : () => _selectOption(idx),
                            child: Container(
                              width: 116,
                              height: 116,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: YaadashtColors.primaryDark.withValues(
                                    alpha: 0.45,
                                  ),
                                  width: 1.6,
                                ),
                              ),
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: Padding(
                                      padding: const EdgeInsets.all(6),
                                      child: CustomPaint(
                                        painter: PolyominoPainter(
                                          coords: _decodeCoords(
                                            _options[idx]['coords'] as List,
                                          ),
                                          anchor: _decodePoint(
                                            Map<String, dynamic>.from(
                                              _options[idx]['anchor'] as Map,
                                            ),
                                          ),
                                          fillColor: YaadashtColors.secondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    left: 0,
                                    child: Container(
                                      width: 22,
                                      height: 22,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: YaadashtColors.surfaceMuted,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: YaadashtColors.border,
                                        ),
                                      ),
                                      child: Text(
                                        '${idx + 1}',
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                              color: YaadashtColors.textPrimary,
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
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Renders normalized integer grid blocks and an anchor orientation dot inside LTR bounds.
class PolyominoPainter extends CustomPainter {
  const PolyominoPainter({
    required this.coords,
    required this.anchor,
    required this.fillColor,
  });

  final List<GridPoint> coords;
  final GridPoint anchor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (coords.isEmpty) return;

    var maxX = 0;
    var maxY = 0;
    for (final p in coords) {
      if (p.x > maxX) maxX = p.x;
      if (p.y > maxY) maxY = p.y;
    }
    final cols = maxX + 1;
    final rows = maxY + 1;
    final cellSize = math.min(size.width / cols, size.height / rows);
    final totalW = cols * cellSize;
    final totalH = rows * cellSize;
    final offsetX = (size.width - totalW) / 2.0;
    final offsetY = (size.height - totalH) / 2.0;

    final fillPaint =
        Paint()
          ..color = fillColor
          ..style = PaintingStyle.fill;
    final borderPaint =
        Paint()
          ..color = YaadashtColors.textPrimary
          ..strokeWidth = 1.8
          ..style = PaintingStyle.stroke;

    for (final p in coords) {
      final rect = Rect.fromLTWH(
        offsetX + p.x * cellSize + 1.5,
        offsetY + p.y * cellSize + 1.5,
        cellSize - 3.0,
        cellSize - 3.0,
      );
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(4));
      canvas.drawRRect(rrect, fillPaint);
      canvas.drawRRect(rrect, borderPaint);

      if (p.x == anchor.x && p.y == anchor.y) {
        final dotPaint = Paint()..color = Colors.white;
        canvas.drawCircle(rect.center, cellSize * 0.22, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant PolyominoPainter old) {
    return old.coords != coords ||
        old.anchor != anchor ||
        old.fillColor != fillColor;
  }
}
