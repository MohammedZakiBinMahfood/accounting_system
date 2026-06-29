import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_table.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/pagination_footer.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../../core/services/snackbar_service.dart';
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
        if (context.mounted) {
          AppSnackbar.showSuccess(context, 'تم حذف العميل بنجاح');
        }
      } catch (e) {
        if (context.mounted) {
          AppSnackbar.showError(context, 'خطأ في حذف العميل: $e');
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
                emptyState: EmptyView(
                  title: 'لا يوجد عملاء',
                  description: 'لم يتم العثور على أي عملاء مطابقة للبحث.',
                  icon: const Icon(Icons.people_outline, size: 64, color: Colors.grey),
                  actionButton: ElevatedButton.icon(
                    onPressed: () {
                      ref.read(selectedCustomerProvider.notifier).set(null);
                      showDialog(
                        context: context,
                        builder: (context) => const CustomerFormDialog(),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة عميل جديد'),
                  ),
                ),
              ),
            ),
            PaginationFooter(
              currentPage: state.currentPage,
              totalItems: state.totalCount,
              rowsPerPage: state.limit,
              onPageChanged: (page) {
                ref.read(customerCurrentPageProvider.notifier).set(page);
              },
            ),
          ],
        );
      },
      loading: () => const TableSkeleton(rows: 6, columns: 4),
      error: (error, stack) => AppErrorWidget(
        message: error.toString(),
        onRetry: () => ref.invalidate(customersListProvider),
      ),
    );
  }
}
