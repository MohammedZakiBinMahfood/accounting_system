import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/services/result.dart';
import '../../../../core/services/failure.dart';

class BackupRepository {
  final SupabaseClient _client;

  const BackupRepository(this._client);

  Future<Result<Map<String, dynamic>>> createBackup() async {
    try {
      final response = await _client.rpc('create_backup_json');
      return Result.success(response as Map<String, dynamic>);
    } catch (e) {
      return Result.failure(Failure(message: 'فشل إنشاء النسخة الاحتياطية: ${e.toString()}'));
    }
  }

  Future<Result<bool>> restoreBackup(Map<String, dynamic> backupData, bool replaceExisting) async {
    try {
      final response = await _client.rpc(
        'restore_backup_json',
        params: {
          'backup': backupData,
          'replace_existing': replaceExisting,
        },
      );
      return Result.success(response as bool);
    } catch (e) {
      return Result.failure(Failure(message: 'فشل استعادة النسخة الاحتياطية: ${e.toString()}'));
    }
  }
}
