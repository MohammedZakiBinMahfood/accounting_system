import 'package:excel/excel.dart';
import '../../../modules/reports/provider/report_provider.dart';
import '../../../modules/customers/models/customer.dart';
import '../../../modules/settings/models/company_setting.dart';
import 'excel_theme.dart';

class StatementExcelExport {
  static void build(
    Excel excel, {
    required StatementData data,
    required Customer customer,
    required CompanySetting settings,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    Sheet sheet = excel['كشف حساب'];
    excel.setDefaultSheet('كشف حساب');
    sheet.isRTL = true;

    int currentRow = 0;

    // Header Title
    sheet.merge(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
                CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: currentRow));
    var cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow));
    cell.value = TextCellValue('كشف حساب عميل');
    cell.cellStyle = ExcelTheme.titleStyle;
    currentRow++;

    // Company Header
    if (settings.printHeaderText != null && settings.printHeaderText!.isNotEmpty) {
      sheet.merge(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
                  CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: currentRow));
      cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow));
      cell.value = TextCellValue(settings.printHeaderText!);
      cell.cellStyle = ExcelTheme.centerStyle;
      currentRow++;
    }

    currentRow++;

    // Customer Info
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow)).value = TextCellValue('اسم العميل:');
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: currentRow)).value = TextCellValue(customer.name);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow)).cellStyle = ExcelTheme.headerStyle;
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: currentRow)).cellStyle = ExcelTheme.normalStyle;
    
    if (customer.phone != null && customer.phone!.isNotEmpty) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: currentRow)).value = TextCellValue('الجوال:');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: currentRow)).value = TextCellValue(customer.phone!);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: currentRow)).cellStyle = ExcelTheme.headerStyle;
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: currentRow)).cellStyle = ExcelTheme.normalStyle;
    }
    currentRow++;

    // Period
    String period = 'جميع الحركات';
    if (startDate != null && endDate != null) {
      period = 'من ${startDate.toIso8601String().split("T").first} إلى ${endDate.toIso8601String().split("T").first}';
    } else if (startDate != null) {
      period = 'من ${startDate.toIso8601String().split("T").first}';
    } else if (endDate != null) {
      period = 'إلى ${endDate.toIso8601String().split("T").first}';
    }
    
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow)).value = TextCellValue('الفترة:');
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: currentRow)).value = TextCellValue(period);
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow)).cellStyle = ExcelTheme.headerStyle;
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: currentRow)).cellStyle = ExcelTheme.normalStyle;
    currentRow += 2;

    // Summary Section
    final summaryHeaders = ['الرصيد الافتتاحي', 'إجمالي دائن', 'إجمالي مدين', 'الرصيد النهائي'];
    final summaryValues = [data.openingBalance, data.totalCredit, data.totalDebit, data.closingBalance];
    
    for (int col = 0; col < 4; col++) {
      final cellH = sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: currentRow));
      cellH.value = TextCellValue(summaryHeaders[col]);
      cellH.cellStyle = ExcelTheme.summaryHeaderStyle;
      
      final cellV = sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: currentRow + 1));
      cellV.value = DoubleCellValue(summaryValues[col]);
      cellV.cellStyle = ExcelTheme.summaryValueStyle;
    }
    currentRow += 3;

    // Table Headers
    final tableHeaders = ['التاريخ', 'البيان / التفاصيل', 'دائن (له)', 'مدين (عليه)', 'الرصيد'];
    for (int col = 0; col < tableHeaders.length; col++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: currentRow));
      cell.value = TextCellValue(tableHeaders[col]);
      cell.cellStyle = ExcelTheme.headerStyle;
      sheet.setColumnWidth(col, col == 1 ? 40.0 : 20.0);
    }
    currentRow++;

    // Table Data
    for (int i = 0; i < data.rows.length; i++) {
      final r = data.rows[i];
      final row = [
        TextCellValue(r.date.toIso8601String().split('T').first),
        TextCellValue(r.description),
        DoubleCellValue(r.credit),
        DoubleCellValue(r.debit),
        DoubleCellValue(r.runningBalance),
      ];
      
      for (int col = 0; col < row.length; col++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: currentRow));
        cell.value = row[col];
        if (col == 0) {
          cell.cellStyle = ExcelTheme.dateStyle;
        } else if (col >= 2) {
          cell.cellStyle = ExcelTheme.currencyStyle;
        } else {
          cell.cellStyle = ExcelTheme.normalStyle;
        }
      }
      currentRow++;
    }

    currentRow += 2;

    // Footer Terms
    if (settings.printTermsText != null && settings.printTermsText!.trim().isNotEmpty) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow)).value = TextCellValue('الشروط والأحكام:');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow)).cellStyle = ExcelTheme.headerStyle;
      currentRow++;
      sheet.merge(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
                  CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: currentRow));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow)).value = TextCellValue(settings.printTermsText!);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow)).cellStyle = ExcelTheme.normalStyle;
      currentRow += 2;
    }

    // Company Footer
    if (settings.printFooterText != null && settings.printFooterText!.trim().isNotEmpty) {
      sheet.merge(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow),
                  CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: currentRow));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow)).value = TextCellValue(settings.printFooterText!);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: currentRow)).cellStyle = ExcelTheme.centerStyle;
    }
  }
}
