import 'package:excel/excel.dart';
import '../../../modules/transactions/models/transaction.dart';
import '../../../modules/customers/models/customer.dart';
import 'excel_theme.dart';

class TransactionsExcelExport {
  static void build(Excel excel, List<Transaction> transactions, List<Customer> customers) {
    Sheet sheet = excel['المعاملات'];
    excel.setDefaultSheet('المعاملات');
    sheet.isRTL = true;

    // Header
    final headers = [
      'التاريخ',
      'العميل',
      'التفاصيل',
      'دائن (له)',
      'مدين (عليه)',
      'الإجمالي'
    ];
    
    sheet.appendRow(headers.map((h) => TextCellValue(h)).toList());

    for (int col = 0; col < headers.length; col++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0));
      cell.cellStyle = ExcelTheme.headerStyle;
      sheet.setColumnWidth(col, 20.0);
    }

    final customerMap = {for (var c in customers) c.id: c.name};

    // Data
    for (int i = 0; i < transactions.length; i++) {
      final t = transactions[i];
      final rowIndex = i + 1;
      
      final customerName = customerMap[t.customerId] ?? 'غير معروف';
      final isCredit = t.total >= 0;
      final credit = isCredit ? t.total : 0.0;
      final debit = isCredit ? 0.0 : t.total.abs();
      
      final row = [
        TextCellValue(t.transactionDate.toIso8601String().split('T').first),
        TextCellValue(customerName),
        TextCellValue(t.details),
        DoubleCellValue(credit),
        DoubleCellValue(debit),
        DoubleCellValue(t.total),
      ];
      
      sheet.appendRow(row);
      
      for (int col = 0; col < row.length; col++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIndex));
        if (col == 0) {
          cell.cellStyle = ExcelTheme.dateStyle;
        } else if (col >= 3) {
          cell.cellStyle = ExcelTheme.currencyStyle;
        } else {
          cell.cellStyle = ExcelTheme.normalStyle;
        }
      }
    }
  }
}
