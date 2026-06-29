import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/result.dart';
import '../../../core/services/failure.dart';
import '../models/audit_log.dart';

class AuditRepository {
  final SupabaseClient _client;

  AuditRepository(this._client);

  Future<Result<List<AuditLog>>> getLogs({
    int limit = 50,
    int offset = 0,
    String? search,
    String? userId,
    String? entity,
    String? action,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      var query = _client.from('audit_logs').select();

      if (search != null && search.isNotEmpty) {
        query = query.or('description.ilike.%$search%,user_email.ilike.%$search%');
      }
      
      if (userId != null && userId.isNotEmpty) {
        query = query.eq('user_id', userId);
      }
      
      if (entity != null && entity.isNotEmpty) {
        query = query.eq('entity', entity);
      }
      
      if (action != null && action.isNotEmpty) {
        query = query.eq('action', action);
      }
      
      if (startDate != null) {
        query = query.gte('created_at', startDate.toIso8601String());
      }
      
      if (endDate != null) {
        final end = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);
        query = query.lte('created_at', end.toIso8601String());
      }

      final response = await query.order('created_at', ascending: false).range(offset, offset + limit - 1);
      final logs = response.map((e) => AuditLog.fromMap(e)).toList();
      return Result.success(logs);
    } catch (e) {
      return Result.failure(Failure(message: 'فشل في تحميل سجلات التدقيق: $e'));
    }
  }
}
