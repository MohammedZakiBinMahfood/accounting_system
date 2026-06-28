import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_table.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/pagination_footer.dart';
import '../models/transaction.dart';
import '../provider/transaction_provider.dart';
import '../pages/transaction_form_dialog.dart';

class TransactionTable extends ConsumerWidget {
  const TransactionTable({super.key});

  void _editTransaction(BuildContext context, WidgetRef ref, Transaction transaction) {
    ref.read(selectedTransactionProvider.notifier).set(transaction);
    showDialog(
      context: context,
      builder: (context) => const TransactionFormDialog(),
    );
  }

  Future<void> _deleteTransaction(BuildContext context, WidgetRef ref, Transaction transaction) async {
    final confirm = await ConfirmDialog.show(
      context,
      title: 'حذف المعاملة',
      message: 'هل أنت متأكد من حذف هذه المعاملة؟',
      isDestructive: true,
      positiveText: 'حذف',
    );

    if (confirm == true) {
      try {
        final result = await ref.read(transactionRepositoryProvider).delete(transaction.id);
        if (result.isFailure) throw Exception(result.failure?.message);
        ref.invalidate(transactionsListProvider);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('خطأ في حذف المعاملة: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsListProvider);

    return transactionsAsync.when(
      data: (state) {
        return Column(
          children: [
            Expanded(
              child: AppTable<Transaction>(
                columns: const [
                  DataColumn(label: Text('م')),
                  DataColumn(label: Text('رقم العميل')),
                  DataColumn(label: Text('التاريخ')),
                  DataColumn(label: Text('التفاصيل')),
                  DataColumn(label: Text('النوع')),
                  DataColumn(label: Text('المبلغ')),
                  DataColumn(label: Text('إجراءات')),
                ],
                rows: state.transactions.map((transaction) {
                  final isCredit = transaction.total >= 0;
                  final amount = transaction.total.abs();

                  return DataRow(
                    cells: [
                      DataCell(Text(transaction.id.toString())),
                      DataCell(Text(transaction.customerId.toString())),
                      DataCell(Text(transaction.transactionDate.toIso8601String().split('T').first)),
                      DataCell(Text(transaction.details)),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isCredit ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isCredit ? 'دائن' : 'مدين',
                            style: TextStyle(
                              color: isCredit ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      DataCell(Text(amount.toStringAsFixed(2))),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _editTransaction(context, ref, transaction),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteTransaction(context, ref, transaction),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
                emptyState: const EmptyView(
                  title: 'لا يوجد معاملات',
                  description: 'حاول تغيير كلمات البحث أو الفلاتر.',
                  icon: Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey),
                ),
              ),
            ),
            PaginationFooter(
              currentPage: state.currentPage,
              totalPages: state.totalPages,
              rowsPerPage: state.limit,
              onPageChanged: (page) {
                ref.read(transactionCurrentPageProvider.notifier).set(page);
              },
            ),
          ],
        );
      },
      loading: () => const LoadingView(),
      error: (error, stack) => Center(child: Text('Error: $error')),
    );
  }
}
