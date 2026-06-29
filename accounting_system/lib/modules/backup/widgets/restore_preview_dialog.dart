import 'package:flutter/material.dart';

class RestorePreviewDialog extends StatefulWidget {
  final Map<String, dynamic> backupData;
  final Function(bool replaceExisting) onConfirm;

  const RestorePreviewDialog({
    super.key,
    required this.backupData,
    required this.onConfirm,
  });

  @override
  State<RestorePreviewDialog> createState() => _RestorePreviewDialogState();
}

class _RestorePreviewDialogState extends State<RestorePreviewDialog> {
  bool _replaceExisting = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.backupData;
    final schemaVersion = data['schema_version']?.toString() ?? 'غير معروف';
    final appVersion = data['app_version']?.toString() ?? 'غير معروف';
    final createdAt = data['created_at'] != null ? DateTime.tryParse(data['created_at'].toString())?.toLocal().toString().split('.')[0] : 'غير معروف';
    
    final companyName = (data['company_settings'] is Map) ? data['company_settings']['company_name'] ?? 'غير محدد' : 'غير محدد';
    final customersCount = (data['customers'] as List?)?.length ?? 0;
    final transactionsCount = (data['transactions'] as List?)?.length ?? 0;

    return AlertDialog(
      title: const Text('معاينة النسخة الاحتياطية'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildInfoRow('تاريخ النسخة:', createdAt),
            _buildInfoRow('اسم الشركة:', companyName),
            _buildInfoRow('عدد العملاء:', customersCount.toString()),
            _buildInfoRow('عدد المعاملات:', transactionsCount.toString()),
            _buildInfoRow('إصدار النظام:', appVersion),
            _buildInfoRow('إصدار المخطط:', schemaVersion),
            const Divider(height: 32),
            const Text(
              'طريقة الاستعادة:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            RadioListTile<bool>(
              title: const Text('دمج البيانات (تحديث ومزامنة)'),
              subtitle: const Text('يحافظ على البيانات الحالية ويحدّثها إن وجدت تعارضات.'),
              value: false,
              groupValue: _replaceExisting,
              onChanged: (val) {
                if (val != null) setState(() => _replaceExisting = val);
              },
            ),
            RadioListTile<bool>(
              title: const Text('استبدال كامل (حذف البيانات الحالية)', style: TextStyle(color: Colors.red)),
              subtitle: const Text('سيتم مسح كافة السجلات في قاعدة البيانات واستبدالها بالنسخة الاحتياطية!'),
              value: true,
              groupValue: _replaceExisting,
              onChanged: (val) {
                if (val != null) setState(() => _replaceExisting = val);
              },
            ),
            if (_replaceExisting)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(8),
                color: Colors.red.withAlpha(25),
                child: const Row(
                  children: [
                    Icon(Icons.warning, color: Colors.red),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'تحذير: هذا الإجراء لا يمكن التراجع عنه. جميع البيانات المضافة بعد تاريخ هذه النسخة سيتم فقدانها.',
                        style: TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _replaceExisting ? Colors.red : null,
          ),
          onPressed: () {
            Navigator.pop(context);
            widget.onConfirm(_replaceExisting);
          },
          child: const Text('تأكيد الاستعادة'),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value ?? ''),
        ],
      ),
    );
  }
}
