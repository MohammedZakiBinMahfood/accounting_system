import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/repositories/repository.dart';
import '../../../../core/services/base_repository.dart';
import '../../../../core/services/result.dart';
import '../../../../core/services/audit_logger.dart';
import '../models/transaction.dart';

class TransactionRepository extends BaseRepository implements Repository<Transaction, int> {
  final SupabaseClient _client;

  const TransactionRepository(this._client);

  @override
  Future<Result<List<Transaction>>> getAll() async {
    return executeList(() async {
      final response = await _client.from('transactions').select().order('transaction_date', ascending: false);
      return (response as List).map((e) => Transaction.fromMap(e as Map<String, dynamic>)).toList();
    });
  }

  @override
  Future<Result<Transaction>> getById(int id) async {
    return execute(() async {
      final response = await _client.from('transactions').select().eq('id', id).single();
      return Transaction.fromMap(response);
    });
  }

  @override
  Future<Result<Transaction>> create(Transaction item) async {
    return execute(() async {
      final response = await _client.from('transactions').insert(item.toInsertPayload()).select().single();
      final created = Transaction.fromMap(response);

      AuditLogger.log(
        action: 'CREATE',
        entity: 'Transaction',
        entityId: created.id.toString(),
        description: 'إضافة معاملة للعميل #${created.customerId}: ${created.details}',
        newData: response,
      );

      return created;
    });
  }

  @override
  Future<Result<Transaction>> update(Transaction item) async {
    return execute(() async {
      final oldResponse = await _client.from('transactions').select().eq('id', item.id).single();
      final response = await _client.from('transactions').update(item.toUpdatePayload()).eq('id', item.id).select().single();
      final updated = Transaction.fromMap(response);

      AuditLogger.log(
        action: 'UPDATE',
        entity: 'Transaction',
        entityId: updated.id.toString(),
        description: 'تعديل معاملة العميل #${updated.customerId}: ${updated.details}',
        oldData: oldResponse,
        newData: response,
      );

      return updated;
    });
  }

  @override
  Future<Result<void>> delete(int id) async {
    return execute(() async {
      final oldResponse = await _client.from('transactions').select().eq('id', id).single();
      await _client.from('transactions').delete().eq('id', id);

      AuditLogger.log(
        action: 'DELETE',
        entity: 'Transaction',
        entityId: id.toString(),
        description: 'حذف معاملة للعميل #${oldResponse['customer_id']}: ${oldResponse['details']}',
        oldData: oldResponse,
      );
    });
  }

  Future<Result<List<Transaction>>> getByCustomerId(int customerId) async {
    return executeList(() async {
      final response = await _client
          .from('transactions')
          .select()
          .eq('customer_id', customerId)
          .order('transaction_date', ascending: false);
      return (response as List).map((e) => Transaction.fromMap(e as Map<String, dynamic>)).toList();
    });
  }

  Future<Result<Map<String, dynamic>>> getPaginated(
    int page, 
    int limit, 
    String query,
    int? customerId,
    String? type,
    DateTime? startDate,
    DateTime? endDate,
  ) async {
    return execute(() async {
      final from = (page - 1) * limit;
      final to = from + limit - 1;

      var queryBuilder = _client.from('transactions').select();

      if (query.isNotEmpty) {
        queryBuilder = queryBuilder.ilike('details', '%$query%');
      }

      if (customerId != null) {
        queryBuilder = queryBuilder.eq('customer_id', customerId);
      }

      if (type == 'Credit') {
        queryBuilder = queryBuilder.gte('total', 0);
      } else if (type == 'Debit') {
        queryBuilder = queryBuilder.lt('total', 0);
      }

      if (startDate != null) {
        final startStr = startDate.toIso8601String().split('T').first;
        queryBuilder = queryBuilder.gte('transaction_date', startStr);
      }

      if (endDate != null) {
        final endStr = endDate.toIso8601String().split('T').first;
        queryBuilder = queryBuilder.lte('transaction_date', endStr);
      }

      final response = await queryBuilder
          .order('transaction_date', ascending: false)
          .range(from, to)
          .count(CountOption.exact);

      final data = (response.data as List)
          .map((e) => Transaction.fromMap(e as Map<String, dynamic>))
          .toList();
          
      return {
        'data': data,
        'count': response.count,
      };
    });
  }
}
