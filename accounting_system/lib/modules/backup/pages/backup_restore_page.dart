import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/services/snackbar_service.dart';
import '../../../core/services/backup/backup_file_service.dart';
import '../providers/backup_provider.dart';
import '../widgets/restore_preview_dialog.dart';

class BackupRestorePage extends ConsumerWidget {
  const BackupRestorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backupState = ref.watch(backupProvider);

    // Listen to state changes to show SnackBar messages
    ref.listen<BackupState>(backupProvider, (previous, current) {
      if (current.error != null && (previous?.error != current.error)) {
        AppSnackbar.showError(context, current.error!);
        ref.read(backupProvider.notifier).clearMessages();
      }
      if (current.successMessage != null && (previous?.successMessage != current.successMessage)) {
        AppSnackbar.showSuccess(context, current.successMessage!);
        ref.read(backupProvider.notifier).clearMessages();
      }
    });

    return AppPage(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(
              title: 'النسخ الاحتياطي والاستعادة',
              subtitle: 'تأمين بياناتك واستعادتها بأمان تام',
            ),
            const SizedBox(height: 32),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (backupState.isLoading) ...[
                            const CircularProgressIndicator(),
                            const SizedBox(height: 16),
                            const Text('جاري معالجة الطلب، يرجى الانتظار...'),
                          ] else ...[
                            const Icon(Icons.cloud_sync, size: 64, color: Colors.blue),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: FilledButton.icon(
                                onPressed: () {
                                  ref.read(backupProvider.notifier).createBackup();
                                },
                                icon: const Icon(Icons.download),
                                label: const Text('إنشاء نسخة احتياطية جديدة', style: TextStyle(fontSize: 16)),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final data = await BackupFileService.pickAndReadBackupFile();
                                  if (data == null) {
                                    if (context.mounted) {
                                      AppSnackbar.showWarning(context, 'تم إلغاء الاختيار أو أن الملف غير صالح');
                                    }
                                    return;
                                  }

                                  if (context.mounted) {
                                    showDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      builder: (context) => RestorePreviewDialog(
                                        backupData: data,
                                        onConfirm: (replaceExisting) {
                                          ref.read(backupProvider.notifier).restoreBackup(data, replaceExisting);
                                        },
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.upload),
                                label: const Text('استعادة نسخة احتياطية من ملف', style: TextStyle(fontSize: 16)),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
