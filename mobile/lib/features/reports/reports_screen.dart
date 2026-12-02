import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';

import '../../app/theme.dart';
import '../../core/database/app_database.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../shared/widgets/research_disclaimer_banner.dart';
import '../../shared/widgets/yaadasht_nav_card.dart';
import '../analytics/analysis_result_model.dart';
import 'research_pdf_generator.dart';
import 'research_report_model.dart';

/// M5.3 Offline Research PDF Report generation, preview, and explicit export workflow.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ResearchReportLanguage _inspectedLanguage = ResearchReportLanguage.english;
  bool _isGenerating = false;
  bool _isExporting = false;
  String? _statusMessage;
  bool _statusIsError = false;
  String? _lastProfileId;
  Uint8List? _generatedPdfBytes;
  ResearchReportData? _generatedReportData;

  String _roleLabel(AppLocalizations l10n, String role) {
    return switch (role) {
      'caregiver' => l10n.roleCaregiver,
      'researcher' => l10n.roleResearcher,
      _ => l10n.roleOlderAdult,
    };
  }

  String _languageDisplayLabel(
    AppLocalizations l10n,
    ResearchReportLanguage lang,
  ) {
    return switch (lang) {
      ResearchReportLanguage.english => l10n.languageEnglish,
      ResearchReportLanguage.urdu => l10n.languageUrdu,
      ResearchReportLanguage.sindhi => l10n.languageSindhi,
    };
  }

  Future<void> _generateReport(
    UserProfileRecord profile,
    DeterministicProfileAnalysis analysis,
  ) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _isGenerating = true;
      _statusMessage = null;
      _statusIsError = false;
    });

    try {
      final reportData = ResearchReportDataBuilder.build(
        profile: profile,
        analysis: analysis,
      );
      final bytes = await const ResearchPdfGenerator().generate(
        reportData,
        language: ResearchReportLanguage.english,
      );
      if (!mounted) return;
      setState(() {
        _generatedReportData = reportData;
        _generatedPdfBytes = bytes;
        _isGenerating = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _statusMessage = l10n.reportGenerationError;
        _statusIsError = true;
      });
    }
  }

  Future<void> _handleSaveOrPrint() async {
    final bytes = _generatedPdfBytes;
    final data = _generatedReportData;
    if (bytes == null || data == null || _isExporting) return;

    final l10n = AppLocalizations.of(context);
    setState(() {
      _isExporting = true;
      _statusMessage = null;
      _statusIsError = false;
    });

    try {
      final confirmed = await ref
          .read(pdfExportServiceProvider)
          .saveOrPrintPdf(pdfBytes: bytes, filename: data.safeFilename);
      if (!mounted) return;
      setState(() {
        _isExporting = false;
        _statusMessage =
            confirmed ? l10n.reportExportConfirmed : l10n.reportExportCanceled;
        _statusIsError = !confirmed;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isExporting = false;
        _statusMessage = l10n.reportExportError;
        _statusIsError = true;
      });
    }
  }

  Future<void> _handleShare() async {
    final bytes = _generatedPdfBytes;
    final data = _generatedReportData;
    if (bytes == null || data == null || _isExporting) return;

    final l10n = AppLocalizations.of(context);
    setState(() {
      _isExporting = true;
      _statusMessage = null;
      _statusIsError = false;
    });

    try {
      final confirmed = await ref
          .read(pdfExportServiceProvider)
          .sharePdf(pdfBytes: bytes, filename: data.safeFilename);
      if (!mounted) return;
      setState(() {
        _isExporting = false;
        _statusMessage =
            confirmed ? l10n.reportExportConfirmed : l10n.reportExportCanceled;
        _statusIsError = !confirmed;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isExporting = false;
        _statusMessage = l10n.reportExportError;
        _statusIsError = true;
      });
    }
  }

  void _openPdfPreview() {
    final bytes = _generatedPdfBytes;
    final data = _generatedReportData;
    if (bytes == null || data == null) return;
    final l10n = AppLocalizations.of(context);

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder:
            (ctx) => Scaffold(
              appBar: AppBar(title: Text(l10n.reportPreviewAction)),
              body: PdfPreview(
                canChangeOrientation: false,
                canChangePageFormat: false,
                canDebug: false,
                allowPrinting: false,
                allowSharing: false,
                pdfFileName: data.safeFilename,
                build: (_) async => bytes,
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final activeProfile = ref.watch(activeProfileProvider);
    final analysisAsync = ref.watch(profileAnalysisProvider);

    if (activeProfile?.id != _lastProfileId) {
      _lastProfileId = activeProfile?.id;
      _generatedPdfBytes = null;
      _generatedReportData = null;
      _statusMessage = null;
      _statusIsError = false;
      if (activeProfile != null) {
        _inspectedLanguage = ResearchReportLanguage.fromAppLocale(
          activeProfile.preferredLocale,
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportsTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: analysisAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error:
                  (_, __) => Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 48,
                          color: YaadashtColors.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.errorGenericLoad,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 14),
                        OutlinedButton(
                          onPressed:
                              () => ref.invalidate(profileAnalysisProvider),
                          child: Text(l10n.retryAction),
                        ),
                      ],
                    ),
                  ),
              data: (bundle) {
                if (activeProfile == null || bundle == null) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 52,
                          color: YaadashtColors.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.noActiveProfile,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.createOrSelectProfilePrompt,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            FilledButton(
                              onPressed: () => context.push('/profiles/new'),
                              child: Text(l10n.createProfileAction),
                            ),
                            OutlinedButton(
                              onPressed: () => context.push('/profiles'),
                              child: Text(l10n.navProfiles),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }

                final payload = bundle.payload;
                final totalRecorded = payload.sessionAnalyses.length;
                final validCompleted = payload.domainAnalyses.values.fold<int>(
                  0,
                  (sum, d) => sum + d.validCompletedSessionCount,
                );

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header description
                      Card(
                        color: YaadashtColors.primaryContainer.withValues(
                          alpha: 0.45,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            l10n.reportScreenSubtitle,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: YaadashtColors.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Step 1: Confirm Participant Profile
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.reportConfirmProfileHeading,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                activeProfile.displayName,
                                style: theme.textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_roleLabel(l10n, activeProfile.role)} · ${l10n.analyticsValidCompletedCount(validCompleted, totalRecorded)}',
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: () => context.push('/profiles'),
                                icon: const Icon(Icons.swap_horiz_rounded),
                                label: Text(l10n.switchProfileAction),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Step 2: Report Language Selector with honest offline glyph-support state
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.reportSelectLanguageHeading,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final lang
                                      in ResearchReportLanguage.values)
                                    ChoiceChip(
                                      key: ValueKey('report_lang_${lang.code}'),
                                      label: Text(
                                        '${_languageDisplayLabel(l10n, lang)} (${lang.isPdfSupported ? l10n.reportLangSupportedTag : l10n.reportLangUnsupportedTag})',
                                      ),
                                      selected: _inspectedLanguage == lang,
                                      onSelected: (_) {
                                        setState(
                                          () => _inspectedLanguage = lang,
                                        );
                                      },
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: YaadashtColors.surfaceMuted,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: YaadashtColors.border,
                                  ),
                                ),
                                child: Text(
                                  l10n.reportLanguageSupportNotice,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Step 3: Privacy Notice
                      Card(
                        color: YaadashtColors.warningBg.withValues(alpha: 0.55),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.privacy_tip_outlined,
                                    color: YaadashtColors.warningText,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      l10n.reportPrivacyNoticeTitle,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            color: YaadashtColors.warningText,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.reportPrivacyNoticeBody,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Empty-data guard or Generate PDF action
                      if (totalRecorded == 0)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.assignment_outlined,
                                  size: 42,
                                  color: YaadashtColors.textSecondary,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.reportNoDataNotice,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyLarge,
                                ),
                                const SizedBox(height: 14),
                                FilledButton.icon(
                                  onPressed: () => context.go('/assessments'),
                                  icon: const Icon(Icons.extension_rounded),
                                  label: Text(l10n.analyticsStartFirstActivity),
                                ),
                              ],
                            ),
                          ),
                        )
                      else ...[
                        FilledButton.icon(
                          key: const ValueKey('generate_research_pdf_btn'),
                          onPressed:
                              _isGenerating
                                  ? null
                                  : () =>
                                      _generateReport(activeProfile, payload),
                          icon:
                              _isGenerating
                                  ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                  : const Icon(Icons.picture_as_pdf_outlined),
                          label: Text(
                            _isGenerating
                                ? l10n.reportGeneratingLabel
                                : l10n.reportGenerateAction,
                          ),
                        ),
                      ],

                      if (_statusMessage != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color:
                                _statusIsError
                                    ? YaadashtColors.warningBg
                                    : YaadashtColors.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _statusMessage!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color:
                                  _statusIsError
                                      ? YaadashtColors.warningText
                                      : YaadashtColors.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],

                      // Step 4: Generated PDF summary + explicit Preview / Save / Share
                      if (_generatedPdfBytes != null &&
                          _generatedReportData != null) ...[
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: YaadashtColors.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        l10n.reportGeneratedReadyTitle,
                                        style: theme.textTheme.titleLarge,
                                      ),
                                    ),
                                    StatusPill(
                                      label:
                                          _generatedReportData!
                                              .metadata
                                              .reportVersion,
                                      isUpcoming: false,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.reportFileInfoLine(
                                    _generatedReportData!.safeFilename,
                                    ((_generatedPdfBytes!.length / 1024)
                                            .ceil())
                                        .toString(),
                                  ),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: YaadashtColors.primaryDark,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  l10n.reportIncludedSectionsSummary,
                                  style: theme.textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: YaadashtColors.surfaceMuted,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.reportDisclaimerPreviewLabel,
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: YaadashtColors.primaryDark,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        ResearchReportData
                                            .mandatoryEnglishDisclaimer,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                OutlinedButton.icon(
                                  key: const ValueKey('preview_pdf_btn'),
                                  onPressed: _openPdfPreview,
                                  icon: const Icon(Icons.visibility_outlined),
                                  label: Text(l10n.reportPreviewAction),
                                ),
                                const SizedBox(height: 10),
                                FilledButton.icon(
                                  key: const ValueKey('save_print_pdf_btn'),
                                  onPressed:
                                      _isExporting ? null : _handleSaveOrPrint,
                                  icon: const Icon(Icons.print_outlined),
                                  label: Text(l10n.reportSavePrintAction),
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton.icon(
                                  key: const ValueKey('share_pdf_btn'),
                                  onPressed: _isExporting ? null : _handleShare,
                                  icon: const Icon(Icons.share_outlined),
                                  label: Text(l10n.reportShareAction),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 18),
                      const ResearchDisclaimerBanner(),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
