import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/search_field.dart';
import '../../customers/provider/customer_provider.dart';
import '../provider/report_provider.dart';

class ReportFilters extends ConsumerWidget {
  const ReportFilters({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customersAsync = ref.watch(customersListProvider);

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        customersAsync.when(
          data: (state) {
            return SizedBox(
              width: 250,
              child: DropdownButtonFormField<int>(
                initialValue: ref.watch(reportCustomerProvider),
                decoration: const InputDecoration(labelText: 'اختر العميل'),
                items: state.customers.map((customer) {
                  return DropdownMenuItem<int>(
                    value: customer.id,
                    child: Text(customer.name),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    ref.read(reportCustomerProvider.notifier).set(val);
                  }
                },
              ),
            );
          },
          loading: () => const CircularProgressIndicator(),
          error: (e, s) => Text('خطأ في تحميل العملاء: $e'),
        ),
        
        SizedBox(
          width: 300,
          child: SearchField(
            hintText: 'البحث في التفاصيل...',
            onChanged: (query) {
              ref.read(reportSearchQueryProvider.notifier).set(query);
            },
          ),
        ),

        // Date Range Filters
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text(
                ref.watch(reportStartDateProvider)?.toIso8601String().split('T').first ?? 'من تاريخ',
              ),
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (date != null) {
                  ref.read(reportStartDateProvider.notifier).set(date);
                }
              },
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text(
                ref.watch(reportEndDateProvider)?.toIso8601String().split('T').first ?? 'إلى تاريخ',
              ),
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (date != null) {
                  ref.read(reportEndDateProvider.notifier).set(date);
                }
              },
            ),
            if (ref.watch(reportStartDateProvider) != null || ref.watch(reportEndDateProvider) != null)
              IconButton(
                icon: const Icon(Icons.clear, color: Colors.red),
                tooltip: 'مسح التاريخ',
                onPressed: () {
                  ref.read(reportStartDateProvider.notifier).set(null);
                  ref.read(reportEndDateProvider.notifier).set(null);
                },
              ),
          ],
        ),
        
        // Refresh button
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: 'تحديث',
          onPressed: () {
            ref.invalidate(customerStatementProvider);
          },
        ),
      ],
    );
  }
}
