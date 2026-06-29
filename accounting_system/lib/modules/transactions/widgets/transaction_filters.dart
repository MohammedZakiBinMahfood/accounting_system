import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/search_field.dart';
import '../provider/transaction_provider.dart';

class TransactionFilters extends ConsumerWidget {
  const TransactionFilters({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 300,
          child: SearchField(
            initialValue: ref.watch(transactionSearchQueryProvider),
            isLoading: ref.watch(transactionsListProvider).isLoading,
            hintText: 'البحث في المعاملات...',
            onChanged: (query) {
              ref.read(transactionCurrentPageProvider.notifier).set(1);
              ref.read(transactionSearchQueryProvider.notifier).set(query);
            },
          ),
        ),
        
        // Transaction Type Filter
        DropdownMenu<String?>(
          hintText: 'النوع',
          initialSelection: ref.watch(transactionTypeFilterProvider),
          onSelected: (value) {
            ref.read(transactionCurrentPageProvider.notifier).set(1);
            ref.read(transactionTypeFilterProvider.notifier).set(value);
          },
          dropdownMenuEntries: const [
            DropdownMenuEntry(value: null, label: 'الكل'),
            DropdownMenuEntry(value: 'Credit', label: 'دائن'),
            DropdownMenuEntry(value: 'Debit', label: 'مدين'),
          ],
        ),

        // Date Range Filters
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text(
                ref.watch(transactionStartDateFilterProvider)?.toIso8601String().split('T').first ?? 'من تاريخ',
              ),
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (date != null) {
                  ref.read(transactionCurrentPageProvider.notifier).set(1);
                  ref.read(transactionStartDateFilterProvider.notifier).set(date);
                }
              },
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text(
                ref.watch(transactionEndDateFilterProvider)?.toIso8601String().split('T').first ?? 'إلى تاريخ',
              ),
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (date != null) {
                  ref.read(transactionCurrentPageProvider.notifier).set(1);
                  ref.read(transactionEndDateFilterProvider.notifier).set(date);
                }
              },
            ),
            if (ref.watch(transactionStartDateFilterProvider) != null || ref.watch(transactionEndDateFilterProvider) != null)
              IconButton(
                icon: const Icon(Icons.clear, color: Colors.red),
                tooltip: 'مسح التاريخ',
                onPressed: () {
                  ref.read(transactionCurrentPageProvider.notifier).set(1);
                  ref.read(transactionStartDateFilterProvider.notifier).set(null);
                  ref.read(transactionEndDateFilterProvider.notifier).set(null);
                },
              ),
          ],
        ),
      ],
    );
  }
}
