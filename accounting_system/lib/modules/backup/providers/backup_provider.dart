import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/services/backup/backup_file_service.dart';
import '../repository/backup_repository.dart';

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  return BackupRepository(ref.watch(supabaseClientProvider));
});

class BackupState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const BackupState({
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  BackupState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return BackupState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class BackupNotifier extends Notifier<BackupState> {
  @override
  BackupState build() => const BackupState();

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true);
  }

  Future<void> createBackup() async {
    state = state.copyWith(isLoading: true, clearError: true, clearSuccess: true);
    
    final repo = ref.read(backupRepositoryProvider);
    final result = await repo.createBackup();

    if (result.isSuccess && result.data != null) {
      final date = DateTime.now().toIso8601String().split('T').first.replaceAll('-', '');
      final filename = 'backup_$date.json';
      
      try {
        await BackupFileService.saveBackupFile(result.data!, filename);
        state = state.copyWith(isLoading: false, successMessage: 'تم إنشاء وحفظ النسخة الاحتياطية بنجاح');
      } catch (e) {
        state = state.copyWith(isLoading: false, error: 'تم التجهيز ولكن فشل حفظ الملف: $e');
      }
    } else {
      state = state.copyWith(isLoading: false, error: result.failure?.message ?? 'حدث خطأ غير معروف');
    }
  }

  Future<void> restoreBackup(Map<String, dynamic> backupData, bool replaceExisting) async {
    state = state.copyWith(isLoading: true, clearError: true, clearSuccess: true);
    
    final repo = ref.read(backupRepositoryProvider);
    final result = await repo.restoreBackup(backupData, replaceExisting);

    if (result.isSuccess && result.data == true) {
      state = state.copyWith(isLoading: false, successMessage: 'تم استعادة النسخة الاحتياطية بنجاح');
    } else {
      state = state.copyWith(isLoading: false, error: result.failure?.message ?? 'فشل الاستعادة');
    }
  }
}

final backupProvider = NotifierProvider<BackupNotifier, BackupState>(BackupNotifier.new);
