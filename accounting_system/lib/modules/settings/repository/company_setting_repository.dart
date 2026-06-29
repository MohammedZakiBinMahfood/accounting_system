import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/services/base_repository.dart';
import '../../../../core/services/result.dart';
import '../../../../core/services/audit_logger.dart';
import '../models/company_setting.dart';

class CompanySettingRepository extends BaseRepository {
  final SupabaseClient _client;

  CompanySettingRepository(this._client);

  Future<Result<CompanySetting>> update(CompanySetting item) async {
    return execute(() async {
      final oldResponse = await _client.from('company_settings').select().eq('id', item.id).single();
      final response = await _client.from('company_settings').update(item.toUpdatePayload()).eq('id', item.id).select().single();
      final updated = CompanySetting.fromMap(response);

      AuditLogger.log(
        action: 'UPDATE_SETTINGS',
        entity: 'CompanySettings',
        entityId: updated.id.toString(),
        description: 'تحديث إعدادات الشركة',
        oldData: oldResponse,
        newData: response,
      );

      return updated;
    });
  }

  /// Fetches the only settings record (id = 1). If it doesn't exist, it creates it and returns it.
  Future<Result<CompanySetting>> getSettings() async {
    return execute(() async {
      try {
        final response = await _client.from('company_settings').select().eq('id', 1).single();
        return CompanySetting.fromMap(response);
      } catch (e) {
        final defaultSetting = const CompanySetting(
          id: 1,
          companyName: 'شركتي',
        );
        final insertResponse = await _client.from('company_settings').insert(defaultSetting.toInsertPayload()).select().single();
        return CompanySetting.fromMap(insertResponse);
      }
    });
  }
}
