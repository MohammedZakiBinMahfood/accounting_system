import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_table.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/pagination_footer.dart';
import '../models/customer.dart';
import '../provider/customer_provider.dart';
import '../pages/customer_form_dialog.dart';

class CustomerTable extends ConsumerWidget {
  const CustomerTable({super.key});

  void _editCustomer(BuildContext context, WidgetRef ref, Customer customer) {
    ref.read(selectedCustomerProvider.notifier).set(customer);
    showDialog(
      context: context,
      builder: (context) => const CustomerFormDialog(),
    );
  }

  Future<void> _deleteCustomer(BuildContext context, WidgetRef ref, Customer customer) async {
    final confirm = await ConfirmDialog.show(
      context,
      title: 'حذف العميل',
      message: 'هل أنت متأكد من حذف ${customer.name}؟',
      isDestructive: true,
      positiveText: 'حذف',
    );

    if (confirm == true) {
      try {
        final result = await ref.read(customerRepositoryProvider).delete(customer.id);
        if (result.isFailure) throw Exception(result.failure?.message);
        ref.invalidate(customersListProvider);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('خطأ في حذف العميل: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customersAsync = ref.watch(customersListProvider);

    return customersAsync.when(
      data: (state) {
        return Column(
          children: [
            Expanded(
              child: AppTable<Customer>(
                columns: const [
                  DataColumn(label: Text('م')),
                  DataColumn(label: Text('الاسم')),
                  DataColumn(label: Text('رقم الجوال')),
                  DataColumn(label: Text('إجراءات')),
                ],
                rows: state.customers.map((customer) {
                  return DataRow(
                    cells: [
                      DataCell(Text(customer.id.toString())),
                      DataCell(Text(customer.name)),
                      DataCell(Text(customer.phone ?? '-')),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _editCustomer(context, ref, customer),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteCustomer(context, ref, customer),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
                emptyState: const EmptyView(
                  title: 'لا يوجد عملاء',
                  description: 'حاول تغيير كلمات البحث.',
                  icon: Icon(Icons.people_outline, size: 64, color: Colors.grey),
                ),
              ),
            ),
            PaginationFooter(
              currentPage: state.currentPage,
              totalPages: state.totalPages,
              rowsPerPage: state.limit,
              onPageChanged: (page) {
                ref.read(customerCurrentPageProvider.notifier).set(page);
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
