import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/repositories/repository.dart';
import '../../../../core/services/base_repository.dart';
import '../../../../core/services/result.dart';
import '../../../../core/services/audit_logger.dart';
import '../models/customer.dart';

class CustomerRepository extends BaseRepository implements Repository<Customer, int> {
  final SupabaseClient _client;

  const CustomerRepository(this._client);

  @override
  Future<Result<List<Customer>>> getAll() async {
    return executeList(() async {
      final response = await _client.from('customers').select().order('created_at', ascending: false);
      return (response as List).map((e) => Customer.fromMap(e as Map<String, dynamic>)).toList();
    });
  }

  @override
  Future<Result<Customer>> getById(int id) async {
    return execute(() async {
      final response = await _client.from('customers').select().eq('id', id).single();
      return Customer.fromMap(response);
    });
  }

  @override
  Future<Result<Customer>> create(Customer item) async {
    return execute(() async {
      final response = await _client.from('customers').insert(item.toInsertPayload()).select().single();
      final created = Customer.fromMap(response);
      
      AuditLogger.log(
        action: 'CREATE',
        entity: 'Customer',
        entityId: created.id.toString(),
        description: 'إضافة عميل جديد: ${created.name}',
        newData: response,
      );
      
      return created;
    });
  }

  @override
  Future<Result<Customer>> update(Customer item) async {
    return execute(() async {
      final oldResponse = await _client.from('customers').select().eq('id', item.id).single();
      final response = await _client.from('customers').update(item.toUpdatePayload()).eq('id', item.id).select().single();
      final updated = Customer.fromMap(response);

      AuditLogger.log(
        action: 'UPDATE',
        entity: 'Customer',
        entityId: updated.id.toString(),
        description: 'تعديل بيانات العميل: ${updated.name}',
        oldData: oldResponse,
        newData: response,
      );

      return updated;
    });
  }

  @override
  Future<Result<void>> delete(int id) async {
    return execute(() async {
      final oldResponse = await _client.from('customers').select().eq('id', id).single();
      await _client.from('customers').delete().eq('id', id);

      AuditLogger.log(
        action: 'DELETE',
        entity: 'Customer',
        entityId: id.toString(),
        description: 'حذف العميل: ${oldResponse['name']}',
        oldData: oldResponse,
      );
    });
  }

  Future<Result<List<Customer>>> search(String query) async {
    return executeList(() async {
      final response = await _client.from('customers').select().ilike('name', '%$query%').order('created_at', ascending: false);
      return (response as List).map((e) => Customer.fromMap(e as Map<String, dynamic>)).toList();
    });
  }

  Future<Result<Map<String, dynamic>>> getPaginated(int page, int limit, String query) async {
    return execute(() async {
      final from = (page - 1) * limit;
      final to = from + limit - 1;

      var queryBuilder = _client.from('customers').select();
      if (query.isNotEmpty) {
        queryBuilder = queryBuilder.ilike('name', '%$query%');
      }
      
      final response = await queryBuilder
          .order('created_at', ascending: false)
          .range(from, to)
          .count(CountOption.exact);
      
      final data = (response.data as List)
          .map((e) => Customer.fromMap(e as Map<String, dynamic>))
          .toList();
          
      return {
        'data': data,
        'count': response.count,
      };
    });
  }
}
