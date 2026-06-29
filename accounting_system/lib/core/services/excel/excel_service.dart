import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../modules/customers/models/customer.dart';
import '../../../modules/transactions/models/transaction.dart';
import '../../../modules/settings/models/company_setting.dart';
import '../../../modules/reports/provider/report_provider.dart';

import 'customers_excel_export.dart';
import 'transactions_excel_export.dart';
import 'statement_excel_export.dart';
import '../audit_logger.dart';

class ExcelService {
  ExcelService._();

  static Future<void> exportCustomers(List<Customer> customers) async {
    var excel = Excel.createExcel();
    CustomersExcelExport.build(excel, customers);
    final date = DateTime.now().toIso8601String().split('T').first.replaceAll('-', '');
    await _saveAndShare(excel, 'customers_$date.xlsx');
    
    AuditLogger.log(
      action: 'EXPORT_EXCEL',
      entity: 'Customer',
      description: 'تصدير قائمة العملاء إلى إكسل',
    );
  }

  static Future<void> exportTransactions(List<Transaction> transactions, List<Customer> customers) async {
    var excel = Excel.createExcel();
    TransactionsExcelExport.build(excel, transactions, customers);
    final date = DateTime.now().toIso8601String().split('T').first.replaceAll('-', '');
    await _saveAndShare(excel, 'transactions_$date.xlsx');
    
    AuditLogger.log(
      action: 'EXPORT_EXCEL',
      entity: 'Transaction',
      description: 'تصدير قائمة المعاملات إلى إكسل',
    );
  }

  static Future<void> exportCustomerStatement({
    required StatementData data,
    required Customer customer,
    required CompanySetting settings,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    var excel = Excel.createExcel();
    StatementExcelExport.build(
      excel,
      data: data,
      customer: customer,
      settings: settings,
      startDate: startDate,
      endDate: endDate,
    );
    final date = DateTime.now().toIso8601String().split('T').first.replaceAll('-', '');
    await _saveAndShare(excel, 'statement_${customer.name.replaceAll(' ', '_')}_$date.xlsx');
    
    AuditLogger.log(
      action: 'EXPORT_EXCEL',
      entity: 'Statement',
      entityId: customer.id.toString(),
      description: 'تصدير كشف حساب العميل: ${customer.name}',
    );
  }

  static Future<void> _saveAndShare(Excel excel, String filename) async {
    final bytes = excel.encode();
    if (bytes == null) return;

    if (kIsWeb) {
      final xFile = XFile.fromData(
        Uint8List.fromList(bytes),
        name: filename,
        mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      await Share.shareXFiles([xFile]);
    } else {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$filename');
      
      await file.writeAsBytes(bytes);
      
      final xFile = XFile(file.path);
      await Share.shareXFiles([xFile]);
    }
  }
}
