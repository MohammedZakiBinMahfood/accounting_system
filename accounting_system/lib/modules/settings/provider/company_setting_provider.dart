import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_providers.dart';
import '../models/company_setting.dart';
import '../repository/company_setting_repository.dart';

final companySettingRepositoryProvider = Provider<CompanySettingRepository>((ref) {
  return CompanySettingRepository(ref.watch(supabaseClientProvider));
});

final companySettingProvider = AsyncNotifierProvider<CompanySettingNotifier, CompanySetting>(CompanySettingNotifier.new);

class CompanySettingNotifier extends AsyncNotifier<CompanySetting> {
  @override
  Future<CompanySetting> build() async {
    final repo = ref.watch(companySettingRepositoryProvider);
    final result = await repo.getSettings();
    if (result.isFailure) {
      throw Exception(result.failure!.message);
    }
    return result.data!;
  }

  Future<void> updateSettings(CompanySetting setting) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(companySettingRepositoryProvider);
      final result = await repo.update(setting);
      if (result.isFailure) {
        state = AsyncValue.error(result.failure!.message, StackTrace.current);
        return;
      }
      state = AsyncValue.data(result.data!);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
