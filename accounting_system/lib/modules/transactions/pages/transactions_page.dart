import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/primary_button.dart';
import '../provider/transaction_provider.dart';
import '../widgets/transaction_filters.dart';
import '../widgets/transaction_table.dart';
import 'transaction_form_dialog.dart';
import '../../../core/services/excel/excel_service.dart';
import '../../customers/provider/customer_provider.dart';

class TransactionsPage extends ConsumerWidget {
  const TransactionsPage({super.key});

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    ref.read(selectedTransactionProvider.notifier).set(null);
    showDialog(
      context: context,
      builder: (context) => const TransactionFormDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSmallScreen = MediaQuery.of(context).size.width < 800;

    return AppPage(
      floatingActionButton: isSmallScreen
          ? FloatingActionButton(
              onPressed: () => _showAddDialog(context, ref),
              child: const Icon(Icons.add),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: 'المعاملات',
              actionButton: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      final transState = ref.read(transactionsListProvider).value;
                      final custState = ref.read(customersListProvider).value;
                      if (transState != null && custState != null) {
                        ExcelService.exportTransactions(transState.transactions, custState.customers);
                      }
                    },
                    icon: const Icon(Icons.table_chart, color: Colors.green),
                    label: const Text('تصدير إكسل', style: TextStyle(color: Colors.green)),
                  ),
                  if (!isSmallScreen) ...[
                    const SizedBox(width: 8),
                    PrimaryButton(
                      onPressed: () => _showAddDialog(context, ref),
                      icon: Icons.add,
                      label: 'إضافة معاملة',
                    ),
                  ],
                ],
              ),
            ),
            const TransactionFilters(),
            const SizedBox(height: 16),
            const Expanded(
              child: TransactionTable(),
            ),
          ],
        ),
      ),
    );
  }
}
