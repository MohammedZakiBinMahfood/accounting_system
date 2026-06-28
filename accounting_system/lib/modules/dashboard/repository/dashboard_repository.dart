import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/services/base_repository.dart';
import '../../../../core/services/result.dart';
import '../../customers/models/customer.dart';
import '../../transactions/models/transaction.dart';
import '../models/dashboard_stats.dart';
import '../models/monthly_chart_data.dart';

class DashboardRepository extends BaseRepository {
  final SupabaseClient _client;

  const DashboardRepository(this._client);

  Future<Result<DashboardStats>> getStats() async {
    return execute(() async {
      // Fetch total customers
      final customersRes = await _client.from('customers').select('id').count(CountOption.exact);
      final totalCustomers = customersRes.count;

      // Fetch active customers (customers with transactions in the last 30 days)
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30)).toIso8601String().split('T').first;
      
      // Using PostgREST to fetch distinct customer_id from transactions
      // Since PostgREST doesn't support distinct counts easily, we can fetch unique customer_ids
      // or just use a simple RPC if this becomes slow, but for MVP fetching the list is okay.
      final activeCustomersRes = await _client
          .from('transactions')
          .select('customer_id')
          .gte('transaction_date', thirtyDaysAgo);
          
      final activeCustomerIds = (activeCustomersRes as List).map((e) => e['customer_id']).toSet();
      final activeCustomers = activeCustomerIds.length;

      // Fetch financial summary via RPC
      final summaryRes = await _client.rpc('get_financial_summary');
      
      double totalCredit = 0.0;
      double totalDebit = 0.0;

      if (summaryRes != null && summaryRes is List && summaryRes.isNotEmpty) {
        final row = summaryRes.first as Map<String, dynamic>;
        totalCredit = double.tryParse(row['total_credit'].toString()) ?? 0.0;
        totalDebit = double.tryParse(row['total_debit'].toString()) ?? 0.0;
      }

      return DashboardStats(
        totalCustomers: totalCustomers,
        activeCustomers: activeCustomers,
        totalCredit: totalCredit,
        totalDebit: totalDebit,
        currentBalance: totalCredit - totalDebit,
      );
    });
  }

  Future<Result<List<Customer>>> getRecentCustomers() async {
    return executeList(() async {
      final response = await _client.from('customers').select().order('created_at', ascending: false).limit(5);
      return (response as List).map((e) => Customer.fromMap(e as Map<String, dynamic>)).toList();
    });
  }

  Future<Result<List<Transaction>>> getRecentTransactions() async {
    return executeList(() async {
      final response = await _client.from('transactions').select('*, customers(name)').order('created_at', ascending: false).limit(10);
      return (response as List).map((e) {
        final map = e as Map<String, dynamic>;
        // Map customer name from joined table
        if (map['customers'] != null) {
          map['customerName'] = map['customers']['name'];
        }
        return Transaction.fromMap(map);
      }).toList();
    });
  }

  Future<Result<List<MonthlyChartData>>> getMonthlyChartData() async {
    return executeList(() async {
      final response = await _client.rpc('get_monthly_transaction_stats');
      return (response as List).map((e) => MonthlyChartData.fromMap(e as Map<String, dynamic>)).toList();
    });
  }
}
