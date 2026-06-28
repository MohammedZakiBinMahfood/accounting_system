import 'package:pdf/widgets.dart' as pw;
import '../../../modules/settings/models/company_setting.dart';
import 'report_theme.dart';

class ReportHeader {
  static pw.Widget build({
    required pw.Context context,
    required CompanySetting settings,
    required String title,
    String? subtitle,
    pw.Widget? extraInfo,
    pw.ImageProvider? headerImage,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (headerImage != null) ...[
          pw.Center(
            child: pw.Image(headerImage, height: 100),
          ),
          pw.SizedBox(height: 16),
        ],
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(settings.companyName, style: ReportTheme.companyNameStyle),
                if (settings.phone != null) pw.Text('هاتف: ${settings.phone}'),
                if (settings.email != null) pw.Text('إيميل: ${settings.email}'),
                if (settings.address != null) pw.Text('العنوان: ${settings.address}'),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(title, style: ReportTheme.titleStyle),
                if (subtitle != null) ...[
                  pw.SizedBox(height: 4),
                  pw.Text(subtitle),
                ],
                pw.SizedBox(height: 4),
                pw.Text('تاريخ الطباعة: ${DateTime.now().toIso8601String().split("T").first}'),
              ],
            ),
          ],
        ),
        pw.Divider(thickness: 1, color: ReportTheme.dividerColor),
        if (settings.printHeaderText != null && settings.printHeaderText!.trim().isNotEmpty) ...[
          pw.SizedBox(height: 8),
          pw.Text(
            settings.printHeaderText!,
            style: ReportTheme.smallStyle,
          ),
          pw.SizedBox(height: 8),
          pw.Divider(thickness: 1, color: ReportTheme.dividerColor),
        ],
        pw.SizedBox(height: 8),
        if (extraInfo != null) extraInfo,
      ],
    );
  }
}
