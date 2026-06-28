import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/repositories/repository.dart';
import '../../../../core/services/base_repository.dart';
import '../../../../core/services/result.dart';
import '../models/currency.dart';

class CurrencyRepository extends BaseRepository implements Repository<Currency, int> {
  final SupabaseClient _client;

  const CurrencyRepository(this._client);

  @override
  Future<Result<List<Currency>>> getAll() async {
    return executeList(() async {
      final response = await _client.from('currencies').select().order('name');
      return (response as List).map((e) => Currency.fromMap(e as Map<String, dynamic>)).toList();
    });
  }

  @override
  Future<Result<Currency>> getById(int id) async {
    return execute(() async {
      final response = await _client.from('currencies').select().eq('id', id).single();
      return Currency.fromMap(response);
    });
  }

  @override
  Future<Result<Currency>> create(Currency item) async {
    return execute(() async {
      final response = await _client.from('currencies').insert(item.toMap()).select().single();
      return Currency.fromMap(response);
    });
  }

  @override
  Future<Result<Currency>> update(Currency item) async {
    return execute(() async {
      final response = await _client.from('currencies').update(item.toMap()).eq('id', item.id).select().single();
      return Currency.fromMap(response);
    });
  }

  @override
  Future<Result<void>> delete(int id) async {
    return execute(() async {
      await _client.from('currencies').delete().eq('id', id);
    });
  }
}
