import 'package:excel/excel.dart';
import '../../../modules/customers/models/customer.dart';
import 'excel_theme.dart';

class CustomersExcelExport {
  static void build(Excel excel, List<Customer> customers) {
    Sheet sheet = excel['العملاء'];
    excel.setDefaultSheet('العملاء');
    sheet.isRTL = true;

    // Header
    final headers = [
      'اسم العميل',
      'رقم الجوال',
      'البريد الإلكتروني',
      'العنوان',
      'ملاحظات',
      'الحالة',
      'تاريخ الإنشاء'
    ];
    
    sheet.appendRow(headers.map((h) => TextCellValue(h)).toList());

    for (int col = 0; col < headers.length; col++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0));
      cell.cellStyle = ExcelTheme.headerStyle;
      // Auto column width logic (simple approximation)
      sheet.setColumnWidth(col, 20.0);
    }

    // Data
    for (int i = 0; i < customers.length; i++) {
      final customer = customers[i];
      final rowIndex = i + 1;
      
      final row = [
        TextCellValue(customer.name),
        TextCellValue(customer.phone ?? ''),
        TextCellValue(customer.email ?? ''),
        TextCellValue(customer.address ?? ''),
        TextCellValue(customer.notes ?? ''),
        TextCellValue(customer.isActive ? 'نشط' : 'غير نشط'),
        TextCellValue(customer.createdAt != null ? customer.createdAt!.toIso8601String().split('T').first : ''),
      ];
      
      sheet.appendRow(row);
      
      for (int col = 0; col < row.length; col++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIndex));
        cell.cellStyle = (col == headers.length - 1) ? ExcelTheme.dateStyle : ExcelTheme.normalStyle;
      }
    }
  }
}
