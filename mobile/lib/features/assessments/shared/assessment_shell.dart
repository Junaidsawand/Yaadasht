import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/app_localizations.dart';

/// Calm, accessible active-assessment wrapper with Pause overlay, Exit guard, and lifecycle pause.
class AssessmentShell extends StatefulWidget {
  const AssessmentShell({
    super.key,
    required this.title,
    required this.currentStep,
    required this.totalSteps,
    required this.isPaused,
    required this.onPause,
    required this.onResume,
    required this.onAbandon,
    required this.child,
  });

  final String title;
  final int currentStep;
  final int totalSteps;
  final bool isPaused;
  final Future<void> Function() onPause;
  final Future<void> Function() onResume;
  final Future<void> Function() onAbandon;
  final Widget child;

  @override
  State<AssessmentShell> createState() => _AssessmentShellState();
}

class _AssessmentShellState extends State<AssessmentShell>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if ((state == AppLifecycleState.paused ||
            state == AppLifecycleState.inactive) &&
        !widget.isPaused) {
      widget.onPause();
    }
  }

  Future<void> _confirmAbandon() async {
    final l10n = AppLocalizations.of(context);
    if (!widget.isPaused) {
      await widget.onPause();
    }
    if (!mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text(l10n.abandonDialogTitle),
          content: Text(l10n.abandonDialogBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: Text(l10n.stayAction),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: YaadashtColors.error,
              ),
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: Text(l10n.leaveAction),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await widget.onAbandon();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final progress =
        widget.totalSteps > 0
            ? (widget.currentStep / widget.totalSteps).clamp(0.0, 1.0)
            : 0.0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _confirmAbandon();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(widget.title),
          actions: [
            if (!widget.isPaused)
              TextButton.icon(
                onPressed: widget.onPause,
                icon: const Icon(Icons.pause_circle_outline_rounded),
                label: Text(l10n.pauseAction),
              ),
            IconButton(
              tooltip: l10n.exitAction,
              icon: const Icon(Icons.close_rounded),
              onPressed: _confirmAbandon,
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            l10n.trialProgressLabel(
                              widget.currentStep,
                              widget.totalSteps,
                            ),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: YaadashtColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 10,
                            backgroundColor: YaadashtColors.surfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child:
                        widget.isPaused
                            ? _PausedOverlay(
                              onResume: widget.onResume,
                              onAbandon: _confirmAbandon,
                            )
                            : widget.child,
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

class _PausedOverlay extends StatelessWidget {
  const _PausedOverlay({required this.onResume, required this.onAbandon});

  final Future<void> Function() onResume;
  final Future<void> Function() onAbandon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.pause_circle_filled_rounded,
                  size: 64,
                  color: YaadashtColors.primary,
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.pausedOverlayTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.pausedOverlayBody,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: YaadashtColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: onResume,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(l10n.resumeAction),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: YaadashtColors.error,
                    side: const BorderSide(color: YaadashtColors.error),
                  ),
                  onPressed: onAbandon,
                  icon: const Icon(Icons.exit_to_app_rounded),
                  label: Text(l10n.leaveAction),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
