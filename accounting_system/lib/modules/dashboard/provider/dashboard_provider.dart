import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_providers.dart';
import '../../customers/models/customer.dart';
import '../../transactions/models/transaction.dart';
import '../models/dashboard_stats.dart';
import '../models/monthly_chart_data.dart';
import '../repository/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(supabaseClientProvider));
});

final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  final result = await repo.getStats();
  if (result.isFailure) throw Exception(result.failure!.message);
  return result.data!;
});

final recentCustomersProvider = FutureProvider<List<Customer>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  final result = await repo.getRecentCustomers();
  if (result.isFailure) throw Exception(result.failure!.message);
  return result.data!;
});

final recentTransactionsProvider = FutureProvider<List<Transaction>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  final result = await repo.getRecentTransactions();
  if (result.isFailure) throw Exception(result.failure!.message);
  return result.data!;
});

final monthlyChartDataProvider = FutureProvider<List<MonthlyChartData>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  final result = await repo.getMonthlyChartData();
  if (result.isFailure) throw Exception(result.failure!.message);
  return result.data!;
});
