import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';

class QuickActionsWidget extends StatelessWidget {
  const QuickActionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('إجراءات سريعة', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  PrimaryButton(
                    label: 'إضافة عميل جديد',
                    icon: Icons.person_add,
                    onPressed: () => context.go('/customers'),
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: 'إضافة حركة جديدة',
                    icon: Icons.add_card,
                    onPressed: () => context.go('/transactions'),
                  ),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    label: 'كشف حساب',
                    icon: Icons.receipt,
                    onPressed: () => context.go('/reports'),
                  ),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    label: 'إعدادات الشركة',
                    icon: Icons.settings,
                    onPressed: () => context.go('/settings'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
