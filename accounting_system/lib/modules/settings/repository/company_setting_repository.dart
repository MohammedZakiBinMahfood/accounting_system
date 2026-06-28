import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/services/base_repository.dart';
import '../../../../core/services/result.dart';
import '../models/company_setting.dart';

class CompanySettingRepository extends BaseRepository {
  final SupabaseClient _client;

  CompanySettingRepository(this._client);

  Future<Result<CompanySetting>> update(CompanySetting item) async {
    return execute(() async {
      final response = await _client.from('company_settings').update(item.toUpdatePayload()).eq('id', item.id).select().single();
      return CompanySetting.fromMap(response);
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
