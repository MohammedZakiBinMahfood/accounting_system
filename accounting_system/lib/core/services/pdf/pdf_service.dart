import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../../../modules/reports/provider/report_provider.dart';
import '../../../modules/customers/models/customer.dart';
import '../../../modules/settings/models/company_setting.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'statement_pdf_generator.dart';
import 'report_theme.dart';
import '../audit_logger.dart';

class PdfService {
  PdfService._();

  /// Engine entry point for Statement PDF
  static Future<Uint8List> generateStatement({
    required StatementData data,
    required Customer customer,
    required CompanySetting settings,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await ReportTheme.initFonts();
    
    pw.ImageProvider? headerImage;
    pw.ImageProvider? footerImage;

    try {
      if (settings.printHeaderImageUrl != null && settings.printHeaderImageUrl!.trim().isNotEmpty) {
        headerImage = await networkImage(settings.printHeaderImageUrl!);
      }
      if (settings.printFooterImageUrl != null && settings.printFooterImageUrl!.trim().isNotEmpty) {
        footerImage = await networkImage(settings.printFooterImageUrl!);
      }
    } catch (e) {
      debugPrint('Failed to load PDF images: $e');
    }

    final pdf = await StatementPdfGenerator.generate(
      data: data,
      customer: customer,
      settings: settings,
      startDate: startDate,
      endDate: endDate,
      headerImage: headerImage,
      footerImage: footerImage,
    );
    
    AuditLogger.log(
      action: 'EXPORT_PDF',
      entity: 'Statement',
      entityId: customer.id.toString(),
      description: 'تصدير كشف حساب PDF للعميل: ${customer.name}',
    );
    
    return pdf;
  }

  static Future<void> preview(String filename, Future<Uint8List> Function() buildPdf) async {
    final pdfBytes = await buildPdf();
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: filename,
    );
  }

  static Future<void> printPdf(String filename, Future<Uint8List> Function() buildPdf) async {
    await preview(filename, buildPdf);
  }

  static Future<void> share(String filename, Future<Uint8List> Function() buildPdf) async {
    final pdfBytes = await buildPdf();
    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: filename,
    );
  }
}
