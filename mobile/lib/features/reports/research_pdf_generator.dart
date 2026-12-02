import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'research_report_model.dart';

/// Generates offline research PDF documents strictly from [ResearchReportData].
class ResearchPdfGenerator {
  const ResearchPdfGenerator();

  static const PdfColor _primaryColor = PdfColor.fromInt(0xFF0F6B66);
  static const PdfColor _primaryDark = PdfColor.fromInt(0xFF0A4D49);
  static const PdfColor _surfaceTint = PdfColor.fromInt(0xFFEAF5F3);
  static const PdfColor _warningBg = PdfColor.fromInt(0xFFFEF3C7);
  static const PdfColor _warningBorder = PdfColor.fromInt(0xFFB45309);
  static const PdfColor _borderColor = PdfColor.fromInt(0xFFCBD5E1);
  static const PdfColor _textPrimary = PdfColor.fromInt(0xFF0F172A);
  static const PdfColor _textMuted = PdfColor.fromInt(0xFF475569);

  Future<pw.Font?> _tryLoadNotoFallback() async {
    try {
      final data = await rootBundle.load('assets/fonts/NotoNaskhArabic.ttf');
      return pw.Font.ttf(data);
    } catch (_) {
      return null;
    }
  }

  /// Generates offline PDF bytes. Supports verified English PDF rendering only.
  Future<Uint8List> generate(
    ResearchReportData data, {
    ResearchReportLanguage language = ResearchReportLanguage.english,
  }) async {
    if (!language.isPdfSupported) {
      throw UnsupportedError(
        'Offline PDF rendering supports English only to avoid RTL glyph corruption.',
      );
    }

    final fallbackFont = await _tryLoadNotoFallback();
    final theme = pw.ThemeData.withFont(
      base: pw.Font.helvetica(),
      bold: pw.Font.helveticaBold(),
      fontFallback: [if (fallbackFont != null) fallbackFont],
    );

    final doc = pw.Document(
      title: 'Yaadasht - Cognitive Activity Research Summary',
      author: 'Yaadasht Offline Research Prototype',
    );

    final generatedStr = ResearchReportDataBuilder.formatIsoTimestamp(
      data.metadata.generatedAtEpochMs,
    );
    final periodStr =
        (data.metadata.reportingPeriodStartMs != null &&
                data.metadata.reportingPeriodEndMs != null)
            ? '${ResearchReportDataBuilder.formatIsoTimestamp(data.metadata.reportingPeriodStartMs!)} to ${ResearchReportDataBuilder.formatIsoTimestamp(data.metadata.reportingPeriodEndMs!)}'
            : 'No recorded sessions';

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 40, 36, 42),
        theme: theme,
        header: (ctx) {
          if (ctx.pageNumber == 1) return pw.SizedBox();
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 10),
            padding: const pw.EdgeInsets.only(bottom: 6),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                bottom: pw.BorderSide(color: _borderColor, width: 0.6),
              ),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Yaadasht - Cognitive Activity Research Summary (Non-Diagnostic)',
                  style: const pw.TextStyle(fontSize: 8.5, color: _textMuted),
                ),
                pw.Text(
                  generatedStr,
                  style: const pw.TextStyle(fontSize: 8.5, color: _textMuted),
                ),
              ],
            ),
          );
        },
        footer: (ctx) => pw.Container(
          margin: const pw.EdgeInsets.only(top: 10),
          padding: const pw.EdgeInsets.only(top: 6),
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(color: _borderColor, width: 0.6),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Research Prototype Only | Report ${data.metadata.reportVersion}',
                style: const pw.TextStyle(fontSize: 8.5, color: _textMuted),
              ),
              pw.Text(
                'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
                style: const pw.TextStyle(fontSize: 8.5, color: _textMuted),
              ),
            ],
          ),
        ),
        build: (ctx) => [
          // A. Report Cover and Identification
          _buildCoverHeader(
            data: data,
            generatedStr: generatedStr,
            periodStr: periodStr,
          ),
          pw.SizedBox(height: 14),

          // B. Prominent Research Disclaimer
          _buildDisclaimerBox(),
          pw.SizedBox(height: 16),

          // C. Assessment Overview
          _sectionTitle('C. Assessment Overview'),
          _buildOverviewTable(data.overview),
          pw.SizedBox(height: 16),

          // D. Domain Summary
          _sectionTitle('D. Domain Summary'),
          for (final dom in data.domains) ..._buildDomainWidgets(dom),
          pw.SizedBox(height: 10),

          // E. Historical Progress
          _sectionTitle('E. Historical Progress & Comparable Trends'),
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 8),
            child: pw.Text(
              'Tables below keep activities and metric units strictly separate and list only sessions sharing compatible cfg_v1 configurations. Incomparable or sparse records are explained rather than merged.',
              style: const pw.TextStyle(fontSize: 9.5, color: _textMuted),
            ),
          ),
          for (final prog in data.progressSections)
            ..._buildProgressWidgets(prog),
          pw.SizedBox(height: 10),

          // F. Data Quality and Limitations
          _sectionTitle('F. Data Quality and Limitations'),
          _buildBulletBox(data.qualityAndLimitations),
          pw.SizedBox(height: 14),

          // G. Methodology and Version Information
          _sectionTitle('G. Methodology and Version Information'),
          _buildMethodologyTable(data.metadata),
        ],
      ),
    );

    return doc.save();
  }

  pw.Widget _buildCoverHeader({
    required ResearchReportData data,
    required String generatedStr,
    required String periodStr,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: _surfaceTint,
        borderRadius: pw.BorderRadius.circular(6),
        border: pw.Border.all(color: _primaryColor, width: 1.0),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'YAADASHT',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: _primaryDark,
              letterSpacing: 1.2,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Cognitive Activity Research Summary',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: _textPrimary,
            ),
          ),
          pw.SizedBox(height: 10),
          _kvRow('Participant Profile', '${data.participantLabel} (${data.participantRoleLabel})'),
          _kvRow('Generated At', generatedStr),
          _kvRow('Reporting Period', periodStr),
          _kvRow('Report Language', 'English (en)'),
          _kvRow('Report Version', data.metadata.reportVersion),
        ],
      ),
    );
  }

  pw.Widget _buildDisclaimerBox() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: _warningBg,
        borderRadius: pw.BorderRadius.circular(6),
        border: pw.Border.all(color: _warningBorder, width: 1.1),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'RESEARCH DISCLAIMER (NON-DIAGNOSTIC)',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: _warningBorder,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            ResearchReportData.mandatoryEnglishDisclaimer,
            style: const pw.TextStyle(
              fontSize: 9.5,
              lineSpacing: 2.5,
              color: _textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildOverviewTable(ReportOverviewSummary o) {
    return pw.TableHelper.fromTextArray(
      border: pw.TableBorder.all(color: _borderColor, width: 0.6),
      headerStyle: pw.TextStyle(
        fontSize: 9.5,
        fontWeight: pw.FontWeight.bold,
        color: _primaryDark,
      ),
      headerDecoration: const pw.BoxDecoration(color: _surfaceTint),
      cellStyle: const pw.TextStyle(fontSize: 9.5, color: _textPrimary),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      headers: const ['Summary Indicator', 'Recorded Value'],
      data: [
        ['Total recorded sessions', '${o.totalRecordedSessions}'],
        ['Valid completed sessions', '${o.validCompletedSessions}'],
        ['Incomplete or excluded sessions', '${o.incompleteOrExcludedSessions}'],
        [
          'Prototype activities covered',
          '${o.coveredActivitiesCount} of ${o.expectedActivitiesCount}',
        ],
        [
          'Activities with comparable multi-session trends',
          '${o.comparableActivityCount}',
        ],
      ],
    );
  }

  List<pw.Widget> _buildDomainWidgets(ReportDomainSection dom) {
    return [
      pw.Container(
        margin: const pw.EdgeInsets.only(top: 4, bottom: 4),
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          color: _surfaceTint,
          borderRadius: pw.BorderRadius.circular(4),
          border: pw.Border.all(color: _borderColor, width: 0.7),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  dom.domainTitle,
                  style: pw.TextStyle(
                    fontSize: 11.5,
                    fontWeight: pw.FontWeight.bold,
                    color: _primaryDark,
                  ),
                ),
                pw.Text(
                  '${dom.coverageStatusLabel} (${dom.distinctCoveredActivitiesCount}/${dom.expectedActivityCount})',
                  style: const pw.TextStyle(fontSize: 9, color: _textMuted),
                ),
              ],
            ),
            pw.SizedBox(height: 3),
            pw.Text(
              'Valid completed sessions in domain: ${dom.validCompletedSessionCount}',
              style: const pw.TextStyle(fontSize: 9, color: _textPrimary),
            ),
            if (dom.missingActivityTitles.isNotEmpty)
              pw.Text(
                'No valid completed data yet: ${dom.missingActivityTitles.join(", ")}',
                style: const pw.TextStyle(fontSize: 8.5, color: _textMuted),
              ),
          ],
        ),
      ),
      for (final act in dom.activitySummaries) ...[
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 4, bottom: 3),
          child: pw.Text(
            '${act.activityTitle}${act.isExploratory ? " [Exploratory]" : ""} - Latest valid: ${act.latestTimestampText}',
            style: pw.TextStyle(
              fontSize: 9.5,
              fontWeight: pw.FontWeight.bold,
              color: _textPrimary,
            ),
          ),
        ),
        pw.TableHelper.fromTextArray(
          border: pw.TableBorder.all(color: _borderColor, width: 0.5),
          headerStyle: pw.TextStyle(
            fontSize: 8.5,
            fontWeight: pw.FontWeight.bold,
            color: _primaryDark,
          ),
          headerDecoration: const pw.BoxDecoration(color: _surfaceTint),
          cellStyle: const pw.TextStyle(fontSize: 8.5, color: _textPrimary),
          cellPadding: const pw.EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 4,
          ),
          headers: const ['Metric', 'Value', 'Unit', 'Notes'],
          data: [
            for (final m in act.metrics)
              [
                '${m.label}${m.isExploratory ? " (Exploratory)" : ""}',
                m.valueText,
                m.unitText,
                m.isAvailable
                    ? m.shortDescription
                    : 'Unavailable/withheld (${m.withheldReasonCode ?? "insufficient data"})',
              ],
          ],
        ),
        if (act.caveats.isNotEmpty)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 3, bottom: 4),
            child: pw.Text(
              'Session caveats: ${act.caveats.join(" ")}',
              style: const pw.TextStyle(fontSize: 8.5, color: _warningBorder),
            ),
          ),
      ],
      if (dom.domainNotes.isNotEmpty)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 3, bottom: 8),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              for (final n in dom.domainNotes)
                pw.Text(
                  '- $n',
                  style: const pw.TextStyle(fontSize: 8.5, color: _textMuted),
                ),
            ],
          ),
        )
      else
        pw.SizedBox(height: 8),
    ];
  }

  List<pw.Widget> _buildProgressWidgets(ReportProgressSection prog) {
    return [
      pw.Container(
        margin: const pw.EdgeInsets.only(top: 4, bottom: 4),
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          borderRadius: pw.BorderRadius.circular(4),
          border: pw.Border.all(color: _borderColor, width: 0.6),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              '${prog.activityTitle} - ${prog.metricTitle} [${prog.unitLabel}]',
              style: pw.TextStyle(
                fontSize: 9.5,
                fontWeight: pw.FontWeight.bold,
                color: _primaryDark,
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              prog.stateExplanation,
              style: const pw.TextStyle(fontSize: 8.5, color: _textPrimary),
            ),
            if (prog.excludedIncompleteCount > 0 ||
                prog.excludedMismatchCount > 0 ||
                prog.excludedWithheldCount > 0) ...[
              pw.SizedBox(height: 2),
              pw.Text(
                'Excluded from trend: ${prog.excludedIncompleteCount} incomplete/blocked, ${prog.excludedMismatchCount} incompatible config, ${prog.excludedWithheldCount} withheld.',
                style: const pw.TextStyle(fontSize: 8.5, color: _warningBorder),
              ),
            ],
          ],
        ),
      ),
      if (prog.comparableRows.length >= 2) ...[
        pw.TableHelper.fromTextArray(
          border: pw.TableBorder.all(color: _borderColor, width: 0.5),
          headerStyle: pw.TextStyle(
            fontSize: 8.5,
            fontWeight: pw.FontWeight.bold,
            color: _primaryDark,
          ),
          headerDecoration: const pw.BoxDecoration(color: _surfaceTint),
          cellStyle: const pw.TextStyle(fontSize: 8.5, color: _textPrimary),
          cellPadding: const pw.EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 4,
          ),
          headers: const ['Step', 'Session Timestamp', 'Observed Value', 'Context'],
          data: [
            for (final r in prog.comparableRows)
              [r.sequenceLabel, r.timestampText, r.valueText, r.contextNote],
          ],
        ),
        pw.SizedBox(height: 6),
      ],
    ];
  }

  pw.Widget _buildBulletBox(List<String> lines) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(5),
        border: pw.Border.all(color: _borderColor, width: 0.7),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          for (final line in lines)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Text(
                '- $line',
                style: const pw.TextStyle(fontSize: 9, color: _textPrimary),
              ),
            ),
        ],
      ),
    );
  }

  pw.Widget _buildMethodologyTable(ResearchReportMetadata m) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.TableHelper.fromTextArray(
          border: pw.TableBorder.all(color: _borderColor, width: 0.6),
          headerStyle: pw.TextStyle(
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            color: _primaryDark,
          ),
          headerDecoration: const pw.BoxDecoration(color: _surfaceTint),
          cellStyle: const pw.TextStyle(fontSize: 9, color: _textPrimary),
          cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          headers: const ['Component', 'Version Identifier'],
          data: [
            ['Report Generator Version', m.reportVersion],
            ['Analytics Engine Version', m.analyticsAlgorithmVersion],
            ['Feature Extractor Version', m.featureEngineVersion],
            ['Config Signature Version', m.configSignatureVersion],
            ['Local Database Schema', 'schemaVersion ${m.databaseSchemaVersion}'],
          ],
        ),
        pw.SizedBox(height: 6),
        pw.Text(
          'All metrics in this report are descriptive behavioral summaries computed offline directly from local participant activity telemetry. No normative population benchmarks or diagnostic classifications are applied.',
          style: const pw.TextStyle(fontSize: 8.5, color: _textMuted),
        ),
      ],
    );
  }

  pw.Widget _sectionTitle(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 13,
          fontWeight: pw.FontWeight.bold,
          color: _primaryDark,
        ),
      ),
    );
  }

  pw.Widget _kvRow(String k, String v) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 2.5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(
              '$k:',
              style: pw.TextStyle(
                fontSize: 9.5,
                fontWeight: pw.FontWeight.bold,
                color: _textMuted,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              v,
              style: const pw.TextStyle(fontSize: 9.5, color: _textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
