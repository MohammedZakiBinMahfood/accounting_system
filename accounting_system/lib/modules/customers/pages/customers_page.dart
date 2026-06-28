import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/primary_button.dart';
import '../provider/customer_provider.dart';
import '../widgets/customer_search.dart';
import '../widgets/customer_table.dart';
import 'customer_form_dialog.dart';

class CustomersPage extends ConsumerWidget {
  const CustomersPage({super.key});

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    ref.read(selectedCustomerProvider.notifier).set(null);
    showDialog(
      context: context,
      builder: (context) => const CustomerFormDialog(),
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
              title: 'العملاء',
              actionButton: !isSmallScreen
                  ? PrimaryButton(
                      onPressed: () => _showAddDialog(context, ref),
                      icon: Icons.add,
                      label: 'إضافة عميل',
                    )
                  : null,
            ),
            const CustomerSearch(),
            const SizedBox(height: 16),
            const Expanded(
              child: CustomerTable(),
            ),
          ],
        ),
      ),
    );
  }
}
