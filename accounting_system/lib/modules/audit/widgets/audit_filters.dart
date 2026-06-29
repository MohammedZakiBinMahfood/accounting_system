import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/audit_provider.dart';

class AuditFilters extends ConsumerWidget {
  const AuditFilters({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(auditFilterProvider);
    final isSmallScreen = MediaQuery.of(context).size.width < 800;

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        SizedBox(
          width: isSmallScreen ? double.infinity : 300,
          child: TextField(
            decoration: const InputDecoration(
              labelText: 'بحث (الوصف، الإيميل)',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => ref.read(auditFilterProvider.notifier).setQuery(value),
          ),
        ),
        SizedBox(
          width: isSmallScreen ? double.infinity : 200,
          child: DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: 'نوع العملية',
              border: OutlineInputBorder(),
            ),
            value: filters.action,
            items: const [
              DropdownMenuItem(value: null, child: Text('الكل')),
              DropdownMenuItem(value: 'LOGIN', child: Text('تسجيل دخول')),
              DropdownMenuItem(value: 'LOGOUT', child: Text('تسجيل خروج')),
              DropdownMenuItem(value: 'CREATE', child: Text('إضافة')),
              DropdownMenuItem(value: 'UPDATE', child: Text('تعديل')),
              DropdownMenuItem(value: 'DELETE', child: Text('حذف')),
              DropdownMenuItem(value: 'EXPORT_PDF', child: Text('تصدير PDF')),
              DropdownMenuItem(value: 'EXPORT_EXCEL', child: Text('تصدير إكسل')),
              DropdownMenuItem(value: 'UPDATE_SETTINGS', child: Text('تحديث إعدادات')),
            ],
            onChanged: (value) => ref.read(auditFilterProvider.notifier).setAction(value),
          ),
        ),
        SizedBox(
          width: isSmallScreen ? double.infinity : 200,
          child: DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: 'الكيان',
              border: OutlineInputBorder(),
            ),
            value: filters.entity,
            items: const [
              DropdownMenuItem(value: null, child: Text('الكل')),
              DropdownMenuItem(value: 'Auth', child: Text('المصادقة')),
              DropdownMenuItem(value: 'Customer', child: Text('العميل')),
              DropdownMenuItem(value: 'Transaction', child: Text('المعاملة')),
              DropdownMenuItem(value: 'CompanySettings', child: Text('الإعدادات')),
              DropdownMenuItem(value: 'Statement', child: Text('كشف الحساب')),
            ],
            onChanged: (value) => ref.read(auditFilterProvider.notifier).setEntity(value),
          ),
        ),
      ],
    );
  }
}
