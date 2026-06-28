import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/services/base_repository.dart';
import '../../../../core/services/result.dart';
import '../../transactions/models/transaction.dart';

class ReportRepository extends BaseRepository {
  final SupabaseClient _client;

  const ReportRepository(this._client);

  Future<Result<double>> getOpeningBalance(int customerId, DateTime startDate) async {
    return execute(() async {
      final startStr = startDate.toIso8601String().split('T').first;
      
      final response = await _client
          .from('transactions')
          .select('total')
          .eq('customer_id', customerId)
          .lt('transaction_date', startStr);
      
      double sum = 0.0;
      for (var row in response as List) {
        sum += double.tryParse(row['total'].toString()) ?? 0.0;
      }
      return sum;
    });
  }

  Future<Result<List<Transaction>>> getStatementTransactions(
    int customerId,
    DateTime? startDate,
    DateTime? endDate,
    String query,
  ) async {
    return executeList(() async {
      var queryBuilder = _client
          .from('transactions')
          .select()
          .eq('customer_id', customerId);

      if (startDate != null) {
        final startStr = startDate.toIso8601String().split('T').first;
        queryBuilder = queryBuilder.gte('transaction_date', startStr);
      }

      if (endDate != null) {
        final endStr = endDate.toIso8601String().split('T').first;
        queryBuilder = queryBuilder.lte('transaction_date', endStr);
      }

      if (query.isNotEmpty) {
        queryBuilder = queryBuilder.ilike('details', '%$query%');
      }

      final response = await queryBuilder.order('transaction_date', ascending: true).order('id', ascending: true);
      
      return (response as List).map((e) => Transaction.fromMap(e as Map<String, dynamic>)).toList();
    });
  }
}
