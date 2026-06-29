import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/page_header.dart';
import '../widgets/audit_filters.dart';
import '../widgets/audit_table.dart';
import '../providers/audit_provider.dart';

class AuditLogsPage extends ConsumerWidget {
  const AuditLogsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppPage(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: 'سجلات النظام',
              subtitle: 'مراقبة وتتبع العمليات التي تم تنفيذها',
              actionButton: IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'تحديث السجلات',
                onPressed: () {
                  ref.invalidate(auditLogsProvider);
                },
              ),
            ),
            const AuditFilters(),
            const SizedBox(height: 16),
            const Expanded(
              child: AuditTable(),
            ),
          ],
        ),
      ),
    );
  }
}
