import 'package:pdf/widgets.dart' as pw;
import 'report_theme.dart';

class ReportFooter {
  static pw.Widget build(pw.Context context, {String? footerText, pw.ImageProvider? footerImage}) {
    return pw.Column(
      children: [
        if (footerImage != null) ...[
          pw.Center(
            child: pw.Image(footerImage, height: 60),
          ),
          pw.SizedBox(height: 8),
        ],
        if (footerText != null && footerText.trim().isNotEmpty) ...[
          pw.Divider(thickness: 1, color: ReportTheme.dividerColor),
          pw.SizedBox(height: 4),
          pw.Text(
            footerText,
            style: ReportTheme.smallStyle,
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 4),
        ],
        pw.Divider(thickness: 1, color: ReportTheme.dividerColor),
        pw.SizedBox(height: 4),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'تم إنشاء هذا التقرير عبر نظام إدارة العملاء - ${DateTime.now().toIso8601String().split(".")[0].replaceAll("T", " ")}',
              style: ReportTheme.smallStyle,
            ),
            pw.Text(
              'صفحة ${context.pageNumber} من ${context.pagesCount}',
              style: ReportTheme.smallStyle,
            ),
          ],
        ),
      ],
    );
  }
}
