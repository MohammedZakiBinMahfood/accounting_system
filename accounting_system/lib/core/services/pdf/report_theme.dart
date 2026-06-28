import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReportTheme {
  static pw.Font? _regularFont;
  static pw.Font? _boldFont;

  /// Loads and caches fonts to avoid repeatedly downloading them.
  static Future<void> initFonts() async {
    _regularFont ??= await PdfGoogleFonts.cairoRegular();
    _boldFont ??= await PdfGoogleFonts.cairoBold();
  }

  static pw.Font get regularFont {
    if (_regularFont == null) throw Exception('Fonts not initialized. Call ReportTheme.initFonts() first.');
    return _regularFont!;
  }

  static pw.Font get boldFont {
    if (_boldFont == null) throw Exception('Fonts not initialized. Call ReportTheme.initFonts() first.');
    return _boldFont!;
  }

  /// Base theme for all reports
  static pw.ThemeData get themeData {
    return pw.ThemeData.withFont(
      base: regularFont,
      bold: boldFont,
    );
  }

  // Standard Colors
  static const primaryColor = PdfColors.blue800;
  static const borderColor = PdfColors.grey300;
  static const dividerColor = PdfColors.grey400;
  static const textLightColor = PdfColors.grey600;
  static const textDarkColor = PdfColors.black;
  static const backgroundGrey = PdfColors.grey100;
  static const oddRowColor = PdfColors.grey50;
  
  static const successColor = PdfColors.green800;
  static const errorColor = PdfColors.red800;

  // Standard Margins
  static const pageMargin = pw.EdgeInsets.all(32);

  // Standard Text Styles
  static pw.TextStyle get titleStyle => pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: primaryColor);
  static pw.TextStyle get companyNameStyle => pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold);
  static pw.TextStyle get headerStyle => pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14);
  static pw.TextStyle get normalStyle => pw.TextStyle(font: regularFont, fontSize: 10);
  static pw.TextStyle get smallStyle => pw.TextStyle(fontSize: 10, color: textLightColor);
  
  static pw.TextStyle get tableHeaderStyle => pw.TextStyle(font: boldFont, fontSize: 10, color: PdfColors.white);

  // Reusable Table Theme
  static pw.TableBorder get tableBorder => pw.TableBorder.all(color: borderColor, width: 0.5);
  static pw.BoxDecoration get tableHeaderDecoration => const pw.BoxDecoration(color: primaryColor);
  static pw.BoxDecoration get tableOddRowDecoration => const pw.BoxDecoration(color: oddRowColor);
}
