import 'package:excel/excel.dart';
void main() {
  var style = CellStyle(
    bold: true,
    fontFamily: getFontFamily(FontFamily.Arial),
    backgroundColorHex: ExcelColor.fromHexString('#E0E0E0'),
    horizontalAlign: HorizontalAlign.Center,
    verticalAlign: VerticalAlign.Center,
    textWrapping: TextWrapping.WrapText,
  );
  print(style);
}
