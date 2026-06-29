import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_table.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../provider/report_provider.dart';

class ReportTable extends ConsumerWidget {
  const ReportTable({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statementAsync = ref.watch(customerStatementProvider);
    final selectedCustomer = ref.watch(reportCustomerProvider);

    if (selectedCustomer == null) {
      return const EmptyView(
        title: 'اختر العميل',
        description: 'الرجاء اختيار العميل لعرض كشف الحساب.',
        icon: Icon(Icons.person_search_outlined, size: 64, color: Colors.grey),
      );
    }

    return statementAsync.when(
      data: (statement) {
        if (statement == null) {
          return const EmptyView(
            title: 'لا يوجد بيانات',
            description: 'لم يتم العثور على أي بيانات لهذا العميل.',
            icon: Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey),
          );
        }

        final theme = Theme.of(context);

        return Column(
          children: [
            // Summary Header
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 0,
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSummaryItem(context, 'الرصيد الافتتاحي', statement.openingBalance),
                    _buildSummaryItem(context, 'إجمالي الدائن', statement.totalCredit),
                    _buildSummaryItem(context, 'إجمالي المدين', statement.totalDebit),
                    _buildSummaryItem(context, 'الرصيد النهائي', statement.closingBalance, isHighlight: true),
                  ],
                ),
              ),
            ),
            
            // Transactions Table
            Expanded(
              child: AppTable<StatementRowModel>(
                columns: const [
                  DataColumn(label: Text('التاريخ')),
                  DataColumn(label: Text('البيان / التفاصيل')),
                  DataColumn(label: Text('مدين (عليه)')),
                  DataColumn(label: Text('دائن (له)')),
                  DataColumn(label: Text('الرصيد')),
                ],
                rows: statement.rows.map((row) {
                  return DataRow(
                    cells: [
                      DataCell(Text(row.date.toIso8601String().split('T').first)),
                      DataCell(Text(row.description)),
                      DataCell(Text(row.debit > 0 ? row.debit.toStringAsFixed(2) : '-')),
                      DataCell(Text(row.credit > 0 ? row.credit.toStringAsFixed(2) : '-')),
                      DataCell(Text(
                        row.runningBalance.toStringAsFixed(2),
                        style: TextStyle(
                          color: row.runningBalance >= 0 ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      )),
                    ],
                  );
                }).toList(),
                emptyState: const EmptyView(
                  title: 'لا يوجد حركات',
                  description: 'لا توجد حركات مسجلة للعميل في هذه الفترة.',
                  icon: Icon(Icons.money_off, size: 64, color: Colors.grey),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => Column(
        children: [
          const CardSkeleton(count: 4),
          const SizedBox(height: 16),
          const Expanded(child: TableSkeleton(rows: 6, columns: 5)),
        ],
      ),
      error: (e, s) => AppErrorWidget(
        message: e.toString(),
        onRetry: () => ref.invalidate(customerStatementProvider),
      ),
    );
  }

  Widget _buildSummaryItem(BuildContext context, String title, double amount, {bool isHighlight = false}) {
    final theme = Theme.of(context);
    final color = amount >= 0 ? Colors.green : Colors.red;
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          amount.toStringAsFixed(2),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: isHighlight ? color : theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
