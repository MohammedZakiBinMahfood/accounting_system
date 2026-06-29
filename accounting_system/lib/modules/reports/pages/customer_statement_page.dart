import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/page_header.dart';
import '../widgets/report_filters.dart';
import '../widgets/report_table.dart';
import '../provider/report_provider.dart';
import '../../customers/provider/customer_provider.dart';
import '../../settings/provider/company_setting_provider.dart';
import '../../../core/services/pdf/pdf_service.dart';
import '../../../core/services/excel/excel_service.dart';

class CustomerStatementPage extends ConsumerWidget {
  const CustomerStatementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppPage(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PdfActionsHeader(),
            ReportFilters(),
            SizedBox(height: 16),
            Expanded(
              child: ReportTable(),
            ),
          ],
        ),
      ),
    );
  }
}

class _PdfActionsHeader extends ConsumerWidget {
  const _PdfActionsHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statementAsync = ref.watch(customerStatementProvider);
    final selectedCustomerId = ref.watch(reportCustomerProvider);
    final customersAsync = ref.watch(customersListProvider);
    final settingsAsync = ref.watch(companySettingProvider);
    final startDate = ref.watch(reportStartDateProvider);
    final endDate = ref.watch(reportEndDateProvider);

    final isReady = statementAsync.hasValue && 
                    statementAsync.value != null && 
                    selectedCustomerId != null && 
                    customersAsync.hasValue &&
                    settingsAsync.hasValue;

    return PageHeader(
      title: 'كشف حساب عميل',
      subtitle: 'عرض وتصفية حركات العميل لمعرفة رصيده الافتتاحي والنهائي',
      actionButton: isReady
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.picture_as_pdf, color: Colors.red),
                  tooltip: 'عرض PDF',
                  onPressed: () {
                    final customer = customersAsync.value!.customers.firstWhere((c) => c.id == selectedCustomerId);
                    PdfService.preview(
                      'Customer_Statement_${customer.name}.pdf',
                      () => PdfService.generateStatement(
                        data: statementAsync.value!,
                        customer: customer,
                        settings: settingsAsync.value!,
                        startDate: startDate,
                        endDate: endDate,
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.print, color: Colors.blue),
                  tooltip: 'طباعة',
                  onPressed: () {
                    final customer = customersAsync.value!.customers.firstWhere((c) => c.id == selectedCustomerId);
                    PdfService.printPdf(
                      'Customer_Statement_${customer.name}.pdf',
                      () => PdfService.generateStatement(
                        data: statementAsync.value!,
                        customer: customer,
                        settings: settingsAsync.value!,
                        startDate: startDate,
                        endDate: endDate,
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.share, color: Colors.green),
                  tooltip: 'مشاركة',
                  onPressed: () {
                    final customer = customersAsync.value!.customers.firstWhere((c) => c.id == selectedCustomerId);
                    PdfService.share(
                      'Customer_Statement_${customer.name}.pdf',
                      () => PdfService.generateStatement(
                        data: statementAsync.value!,
                        customer: customer,
                        settings: settingsAsync.value!,
                        startDate: startDate,
                        endDate: endDate,
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.table_chart, color: Colors.green),
                  tooltip: 'تصدير إكسل',
                  onPressed: () {
                    final customer = customersAsync.value!.customers.firstWhere((c) => c.id == selectedCustomerId);
                    ExcelService.exportCustomerStatement(
                      data: statementAsync.value!,
                      customer: customer,
                      settings: settingsAsync.value!,
                      startDate: startDate,
                      endDate: endDate,
                    );
                  },
                ),
              ],
            )
          : null,
    );
  }
}
