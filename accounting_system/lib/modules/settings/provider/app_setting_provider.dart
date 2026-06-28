import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_providers.dart';
import '../models/app_setting.dart';
import '../repository/app_setting_repository.dart';

final appSettingRepositoryProvider = Provider<AppSettingRepository>((ref) {
  return AppSettingRepository(ref.watch(supabaseClientProvider));
});

final appSettingsListProvider = FutureProvider<List<AppSetting>>((ref) async {
  final repository = ref.watch(appSettingRepositoryProvider);
  final result = await repository.getAll();
  if (result.isFailure) {
    throw Exception(result.failure?.message);
  }
  return result.data ?? [];
});

class SelectedAppSettingNotifier extends Notifier<AppSetting?> {
  @override
  AppSetting? build() => null;
  void set(AppSetting? value) => state = value;
}
final selectedAppSettingProvider = NotifierProvider<SelectedAppSettingNotifier, AppSetting?>(SelectedAppSettingNotifier.new);

class IsAppSettingLoadingNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool value) => state = value;
}
final isAppSettingLoadingProvider = NotifierProvider<IsAppSettingLoadingNotifier, bool>(IsAppSettingLoadingNotifier.new);
