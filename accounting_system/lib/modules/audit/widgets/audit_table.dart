import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/audit_provider.dart';
import 'dart:convert';

class AuditTable extends ConsumerWidget {
  const AuditTable({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(auditLogsProvider);

    return logsAsync.when(
      data: (logs) {
        if (logs.isEmpty) {
          return const Center(child: Text('لا توجد سجلات مطابقة'));
        }
        return ListView.builder(
          itemCount: logs.length,
          itemBuilder: (context, index) {
            final log = logs[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8.0),
              child: ListTile(
                title: Text('${log.action} - ${log.entity}'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(log.description ?? ''),
                    Text(
                      '${log.userEmail ?? log.userId} • ${log.createdAt.toLocal().toString().split('.')[0]}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _showDetailsDialog(context, log),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('خطأ: $e')),
    );
  }

  void _showDetailsDialog(BuildContext context, dynamic log) {
    showDialog(
      context: context,
      builder: (context) {
        final encoder = const JsonEncoder.withIndent('  ');
        final oldDataStr = log.oldData != null ? encoder.convert(log.oldData) : 'لا يوجد بيانات سابقة';
        final newDataStr = log.newData != null ? encoder.convert(log.newData) : 'لا يوجد بيانات جديدة';

        return AlertDialog(
          title: const Text('تفاصيل السجل'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('البيانات السابقة:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8.0),
                    color: Colors.grey[200],
                    child: SelectableText(oldDataStr, style: const TextStyle(fontFamily: 'monospace')),
                  ),
                  const SizedBox(height: 16),
                  const Text('البيانات الجديدة:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8.0),
                    color: Colors.grey[200],
                    child: SelectableText(newDataStr, style: const TextStyle(fontFamily: 'monospace')),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إغلاق'),
            ),
          ],
        );
      },
    );
  }
}
