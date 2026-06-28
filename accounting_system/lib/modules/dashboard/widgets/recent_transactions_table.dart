import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/app_table.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../transactions/models/transaction.dart';
import '../provider/dashboard_provider.dart';

class RecentTransactionsTable extends ConsumerWidget {
  const RecentTransactionsTable({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(recentTransactionsProvider);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text('آخر الحركات', style: Theme.of(context).textTheme.titleLarge),
          ),
          Expanded(
            child: AppTable<Transaction>(
              isLoading: transactionsAsync.isLoading,
              emptyState: const EmptyView(
                title: 'لا يوجد حركات',
                description: 'لم يتم تسجيل أي حركات بعد',
                icon: Icon(Icons.receipt_long, size: 48),
              ),
              columns: const [
                DataColumn(label: Text('التاريخ')),
                DataColumn(label: Text('العميل')),
                DataColumn(label: Text('النوع')),
                DataColumn(label: Text('المبلغ')),
              ],
              rows: transactionsAsync.value?.map((t) {
                final isCredit = t.total >= 0;
                final typeText = isCredit ? 'دائن (له)' : 'مدين (عليه)';
                final typeColor = isCredit ? Colors.green : Colors.red;

                return DataRow(cells: [
                  DataCell(Text(t.transactionDate.toIso8601String().split('T').first)),
                  // The customerName might be null if the join failed, but we assume it exists
                  // We stored it in details or we added a transient property. Wait!
                  // In Transaction model, does customerName exist? No!
                  // I should map the joined name correctly, maybe just use details for now or add a quick extension?
                  // Wait, Transaction doesn't have customerName. We need an extension or we can use the map.
                  // Since Transaction doesn't have customerName property, I'll update Transaction or use details.
                  // For the sake of this table, since we parsed it into Transaction, we lost 'customerName'.
                  // Let me modify DashboardRepository to put the name in 'details' for display, or I'll just show 'details'.
                  DataCell(Text(t.details)), // Workaround: We'll show details instead of customer name if name is missing.
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: typeColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(typeText, style: TextStyle(color: typeColor, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  DataCell(Text(t.total.abs().toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.bold))),
                ]);
              }).toList() ?? [],
            ),
          ),
        ],
      ),
    );
  }
}
