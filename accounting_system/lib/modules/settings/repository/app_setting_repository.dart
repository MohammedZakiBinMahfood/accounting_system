import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/repositories/repository.dart';
import '../../../../core/services/base_repository.dart';
import '../../../../core/services/result.dart';
import '../models/app_setting.dart';

class AppSettingRepository extends BaseRepository implements Repository<AppSetting, int> {
  final SupabaseClient _client;

  const AppSettingRepository(this._client);

  @override
  Future<Result<List<AppSetting>>> getAll() async {
    return executeList(() async {
      final response = await _client.from('app_settings').select();
      return (response as List).map((e) => AppSetting.fromMap(e as Map<String, dynamic>)).toList();
    });
  }

  @override
  Future<Result<AppSetting>> getById(int id) async {
    return execute(() async {
      final response = await _client.from('app_settings').select().eq('id', id).single();
      return AppSetting.fromMap(response);
    });
  }

  @override
  Future<Result<AppSetting>> create(AppSetting item) async {
    return execute(() async {
      final response = await _client.from('app_settings').insert(item.toMap()).select().single();
      return AppSetting.fromMap(response);
    });
  }

  @override
  Future<Result<AppSetting>> update(AppSetting item) async {
    return execute(() async {
      final response = await _client.from('app_settings').update(item.toMap()).eq('id', item.id).select().single();
      return AppSetting.fromMap(response);
    });
  }

  @override
  Future<Result<void>> delete(int id) async {
    return execute(() async {
      await _client.from('app_settings').delete().eq('id', id);
    });
  }
}
