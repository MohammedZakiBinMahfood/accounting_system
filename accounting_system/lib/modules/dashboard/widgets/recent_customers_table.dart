import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/app_table.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../customers/models/customer.dart';
import '../provider/dashboard_provider.dart';

class RecentCustomersTable extends ConsumerWidget {
  const RecentCustomersTable({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customersAsync = ref.watch(recentCustomersProvider);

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
            child: Text('العملاء الجدد', style: Theme.of(context).textTheme.titleLarge),
          ),
          Expanded(
            child: AppTable<Customer>(
              isLoading: customersAsync.isLoading,
              emptyState: const EmptyView(
                title: 'لا يوجد عملاء',
                description: 'لم يتم إضافة أي عملاء بعد',
                icon: Icon(Icons.people_outline, size: 48),
              ),
              columns: const [
                DataColumn(label: Text('الاسم')),
                DataColumn(label: Text('الجوال')),
                DataColumn(label: Text('تاريخ الإضافة')),
              ],
              rows: customersAsync.value?.map((c) {
                return DataRow(cells: [
                  DataCell(Text(c.name)),
                  DataCell(Text(c.phone ?? '-')),
                  DataCell(Text(c.createdAt?.toIso8601String().split('T').first ?? '-')),
                ]);
              }).toList() ?? [],
            ),
          ),
        ],
      ),
    );
  }
}
