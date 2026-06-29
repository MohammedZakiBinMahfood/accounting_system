import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class AuditLogger {
  static final SupabaseClient _client = Supabase.instance.client;

  static Future<void> log({
    required String action,
    required String entity,
    String? entityId,
    String? description,
    Map<String, dynamic>? oldData,
    Map<String, dynamic>? newData,
  }) async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return;

      await _client.from('audit_logs').insert({
        'user_id': user.id,
        'user_email': user.email,
        'action': action,
        'entity': entity,
        'entity_id': entityId,
        'description': description,
        'old_data': oldData,
        'new_data': newData,
      });
    } catch (e) {
      debugPrint('Audit Log Error: $e');
    }
  }
}
