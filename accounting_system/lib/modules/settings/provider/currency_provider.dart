import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_providers.dart';
import '../models/currency.dart';
import '../repository/currency_repository.dart';

final currencyRepositoryProvider = Provider<CurrencyRepository>((ref) {
  return CurrencyRepository(ref.watch(supabaseClientProvider));
});

final currenciesListProvider = FutureProvider<List<Currency>>((ref) async {
  final repository = ref.watch(currencyRepositoryProvider);
  final result = await repository.getAll();
  if (result.isFailure) {
    throw Exception(result.failure?.message);
  }
  return result.data ?? [];
});

class SelectedCurrencyNotifier extends Notifier<Currency?> {
  @override
  Currency? build() => null;
  void set(Currency? value) => state = value;
}
final selectedCurrencyProvider = NotifierProvider<SelectedCurrencyNotifier, Currency?>(SelectedCurrencyNotifier.new);

class IsCurrencyLoadingNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool value) => state = value;
}
final isCurrencyLoadingProvider = NotifierProvider<IsCurrencyLoadingNotifier, bool>(IsCurrencyLoadingNotifier.new);
