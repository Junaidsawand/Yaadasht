import 'dart:typed_data';

import 'package:printing/printing.dart';

/// Explicit user-initiated PDF export operations returning OS confirmation booleans.
abstract class PdfExportService {
  /// Opens OS print / save-to-PDF dialog. Returns `true` only if confirmed by platform.
  Future<bool> saveOrPrintPdf({
    required Uint8List pdfBytes,
    required String filename,
  });

  /// Opens OS share sheet. Returns `true` only if share completion is confirmed.
  Future<bool> sharePdf({
    required Uint8List pdfBytes,
    required String filename,
  });
}

/// Default offline device implementation powered by `printing`.
class PrintingPdfExportService implements PdfExportService {
  const PrintingPdfExportService();

  @override
  Future<bool> saveOrPrintPdf({
    required Uint8List pdfBytes,
    required String filename,
  }) async {
    return Printing.layoutPdf(
      name: filename,
      onLayout: (_) async => pdfBytes,
    );
  }

  @override
  Future<bool> sharePdf({
    required Uint8List pdfBytes,
    required String filename,
  }) async {
    return Printing.sharePdf(bytes: pdfBytes, filename: filename);
  }
}
