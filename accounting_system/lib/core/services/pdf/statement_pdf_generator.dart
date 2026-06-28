import 'dart:typed_data';
import '../../../modules/reports/provider/report_provider.dart';
import '../../../modules/customers/models/customer.dart';
import '../../../modules/settings/models/company_setting.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'report_theme.dart';
import 'report_header.dart';
import 'report_footer.dart';

class StatementPdfGenerator {
  static Future<Uint8List> generate({
    required StatementData data,
    required Customer customer,
    required CompanySetting settings,
    required DateTime? startDate,
    required DateTime? endDate,
    pw.ImageProvider? headerImage,
    pw.ImageProvider? footerImage,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: ReportTheme.pageMargin,
        textDirection: pw.TextDirection.rtl,
        theme: ReportTheme.themeData,
        header: (context) => _buildHeader(context, customer, settings, startDate, endDate, headerImage),
        footer: (context) => ReportFooter.build(context, footerText: settings.printFooterText, footerImage: footerImage),
        build: (context) => [
          pw.SizedBox(height: 20),
          _buildSummary(data),
          pw.SizedBox(height: 20),
          _buildTable(data),
          if (settings.printTermsText != null && settings.printTermsText!.trim().isNotEmpty) ...[
            pw.SizedBox(height: 20),
            pw.Text(
              'الشروط والأحكام:',
              style: ReportTheme.headerStyle,
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              settings.printTermsText!,
              style: ReportTheme.smallStyle,
            ),
          ],
        ],
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildHeader(
    pw.Context context,
    Customer customer,
    CompanySetting settings,
    DateTime? startDate,
    DateTime? endDate,
    pw.ImageProvider? headerImage,
  ) {
    String period = 'جميع الحركات';
    if (startDate != null && endDate != null) {
      period = 'من ${startDate.toIso8601String().split("T").first} إلى ${endDate.toIso8601String().split("T").first}';
    } else if (startDate != null) {
      period = 'من ${startDate.toIso8601String().split("T").first}';
    } else if (endDate != null) {
      period = 'إلى ${endDate.toIso8601String().split("T").first}';
    }

    return ReportHeader.build(
      context: context,
      settings: settings,
      title: 'كشف حساب عميل',
      subtitle: 'الفترة: $period',
      headerImage: headerImage,
      extraInfo: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('اسم العميل: ${customer.name}', style: ReportTheme.headerStyle),
              if (customer.phone != null) pw.Text('رقم الجوال: ${customer.phone}'),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSummary(StatementData data) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: ReportTheme.backgroundGrey,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        border: pw.Border.all(color: ReportTheme.borderColor),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          _summaryBox('الرصيد الافتتاحي', data.openingBalance),
          _summaryBox('إجمالي دائن', data.totalCredit),
          _summaryBox('إجمالي مدين', data.totalDebit),
          _summaryBox('الرصيد النهائي', data.closingBalance, isHighlight: true),
        ],
      ),
    );
  }

  static pw.Widget _summaryBox(String title, double amount, {bool isHighlight = false}) {
    return pw.Column(
      children: [
        pw.Text(title, style: const pw.TextStyle(fontSize: 12, color: ReportTheme.textLightColor)),
        pw.SizedBox(height: 4),
        pw.Text(
          amount.toStringAsFixed(2),
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
            color: isHighlight 
                ? (amount >= 0 ? ReportTheme.successColor : ReportTheme.errorColor)
                : ReportTheme.textDarkColor,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildTable(StatementData data) {
    final headers = [
      'التاريخ',
      'البيان / التفاصيل',
      'مدين (عليه)',
      'دائن (له)',
      'الرصيد',
    ];

    final tableData = data.rows.map((row) {
      return [
        row.date.toIso8601String().split('T').first,
        row.description,
        row.debit > 0 ? row.debit.toStringAsFixed(2) : '-',
        row.credit > 0 ? row.credit.toStringAsFixed(2) : '-',
        row.runningBalance.toStringAsFixed(2),
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: tableData,
      border: ReportTheme.tableBorder,
      headerStyle: ReportTheme.tableHeaderStyle,
      headerDecoration: ReportTheme.tableHeaderDecoration,
      cellStyle: ReportTheme.normalStyle,
      cellAlignments: {
        0: pw.Alignment.centerRight,
        1: pw.Alignment.centerRight,
        2: pw.Alignment.center,
        3: pw.Alignment.center,
        4: pw.Alignment.center,
      },
      headerAlignments: {
        0: pw.Alignment.centerRight,
        1: pw.Alignment.centerRight,
        2: pw.Alignment.center,
        3: pw.Alignment.center,
        4: pw.Alignment.center,
      },
      oddRowDecoration: ReportTheme.tableOddRowDecoration,
    );
  }

}
