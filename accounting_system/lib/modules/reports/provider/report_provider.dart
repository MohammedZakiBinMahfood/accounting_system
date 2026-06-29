import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_providers.dart';
import '../repository/report_repository.dart';

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepository(ref.watch(supabaseClientProvider));
});

class ReportSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String query) => state = query;
}
final reportSearchQueryProvider = NotifierProvider<ReportSearchQueryNotifier, String>(ReportSearchQueryNotifier.new);

class ReportCustomerNotifier extends Notifier<int?> {
  @override
  int? build() => null;
  void set(int? id) => state = id;
}
final reportCustomerProvider = NotifierProvider<ReportCustomerNotifier, int?>(ReportCustomerNotifier.new);

class ReportStartDateNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;
  void set(DateTime? date) => state = date;
}
final reportStartDateProvider = NotifierProvider<ReportStartDateNotifier, DateTime?>(ReportStartDateNotifier.new);

class ReportEndDateNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;
  void set(DateTime? date) => state = date;
}
final reportEndDateProvider = NotifierProvider<ReportEndDateNotifier, DateTime?>(ReportEndDateNotifier.new);

class StatementRowModel {
  final DateTime date;
  final String description;
  final double debit;
  final double credit;
  final double runningBalance;

  StatementRowModel({
    required this.date,
    required this.description,
    required this.debit,
    required this.credit,
    required this.runningBalance,
  });
}

class StatementData {
  final double openingBalance;
  final List<StatementRowModel> rows;
  final double closingBalance;
  final double totalDebit;
  final double totalCredit;

  StatementData({
    required this.openingBalance,
    required this.rows,
    required this.closingBalance,
    required this.totalDebit,
    required this.totalCredit,
  });
}

final customerStatementProvider = FutureProvider<StatementData?>((ref) async {
  final customerId = ref.watch(reportCustomerProvider);
  if (customerId == null) return null; // No statement without customer

  final repository = ref.watch(reportRepositoryProvider);
  final startDate = ref.watch(reportStartDateProvider);
  final endDate = ref.watch(reportEndDateProvider);
  final query = ref.watch(reportSearchQueryProvider);

  double openingBalance = 0.0;
  
  if (startDate != null && query.isEmpty) {
    // Only calculate opening balance if there is a start date and no search query
    // Search query modifies the sequence, but running balance technically shouldn't care?
    // According to accounting, if there's a search query, opening balance might not be accurate for the filtered view.
    // We will calculate opening balance for the date, regardless of search query.
    final obResult = await repository.getOpeningBalance(customerId, startDate);
    if (obResult.isFailure) throw Exception(obResult.failure?.message);
    openingBalance = obResult.data ?? 0.0;
  } else if (startDate == null) {
    // If no start date, opening balance is 0 since we start from the beginning of time.
    openingBalance = 0.0;
  }

  final transResult = await repository.getStatementTransactions(customerId, startDate, endDate, query);
  if (transResult.isFailure) throw Exception(transResult.failure?.message);

  final transactions = transResult.data ?? [];
  final rows = <StatementRowModel>[];
  
  double runningBalance = openingBalance;
  double totalDebit = 0.0;
  double totalCredit = 0.0;

  for (final t in transactions) {
    final amount = t.total.abs();
    final isCredit = t.total >= 0;
    
    final credit = isCredit ? amount : 0.0;
    final debit = isCredit ? 0.0 : amount;
    
    totalCredit += credit;
    totalDebit += debit;
    
    runningBalance += t.total; // total is already signed correctly
    
    String desc = t.details;
    if (t.quantity != null && t.quantity! > 1) {
      desc += '\n(سعر الوحدة: ${t.price}، الكمية: ${t.quantity})';
    }

    rows.add(StatementRowModel(
      date: t.transactionDate,
      description: desc,
      debit: debit,
      credit: credit,
      runningBalance: runningBalance,
    ));
  }

  return StatementData(
    openingBalance: openingBalance,
    rows: rows,
    closingBalance: runningBalance,
    totalDebit: totalDebit,
    totalCredit: totalCredit,
  );
});
