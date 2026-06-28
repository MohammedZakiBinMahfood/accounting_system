import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_providers.dart';
import '../models/transaction.dart';
import '../repository/transaction_repository.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(ref.watch(supabaseClientProvider));
});

class TransactionPaginationState {
  final List<Transaction> transactions;
  final int totalCount;
  final int currentPage;
  final int totalPages;
  final int limit;

  TransactionPaginationState({
    required this.transactions,
    required this.totalCount,
    required this.currentPage,
    required this.totalPages,
    required this.limit,
  });
}

class TransactionCurrentPageNotifier extends Notifier<int> {
  @override
  int build() => 1;
  void set(int page) => state = page;
}
final transactionCurrentPageProvider = NotifierProvider<TransactionCurrentPageNotifier, int>(TransactionCurrentPageNotifier.new);

class TransactionSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String query) => state = query;
}
final transactionSearchQueryProvider = NotifierProvider<TransactionSearchQueryNotifier, String>(TransactionSearchQueryNotifier.new);

class TransactionCustomerFilterNotifier extends Notifier<int?> {
  @override
  int? build() => null;
  void set(int? customerId) => state = customerId;
}
final transactionCustomerFilterProvider = NotifierProvider<TransactionCustomerFilterNotifier, int?>(TransactionCustomerFilterNotifier.new);

class TransactionTypeFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? type) => state = type;
}
final transactionTypeFilterProvider = NotifierProvider<TransactionTypeFilterNotifier, String?>(TransactionTypeFilterNotifier.new);

class TransactionStartDateFilterNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;
  void set(DateTime? date) => state = date;
}
final transactionStartDateFilterProvider = NotifierProvider<TransactionStartDateFilterNotifier, DateTime?>(TransactionStartDateFilterNotifier.new);

class TransactionEndDateFilterNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;
  void set(DateTime? date) => state = date;
}
final transactionEndDateFilterProvider = NotifierProvider<TransactionEndDateFilterNotifier, DateTime?>(TransactionEndDateFilterNotifier.new);


final transactionsListProvider = FutureProvider<TransactionPaginationState>((ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  final page = ref.watch(transactionCurrentPageProvider);
  final query = ref.watch(transactionSearchQueryProvider);
  final customerId = ref.watch(transactionCustomerFilterProvider);
  final type = ref.watch(transactionTypeFilterProvider);
  final startDate = ref.watch(transactionStartDateFilterProvider);
  final endDate = ref.watch(transactionEndDateFilterProvider);
  
  final limit = 10;

  final result = await repository.getPaginated(
    page, 
    limit, 
    query, 
    customerId, 
    type, 
    startDate, 
    endDate
  );

  if (result.isFailure) {
    throw Exception(result.failure?.message);
  }

  final map = result.data!;
  final data = map['data'] as List<Transaction>;
  final count = map['count'] as int;
  final totalPages = (count / limit).ceil();

  return TransactionPaginationState(
    transactions: data,
    totalCount: count,
    currentPage: page,
    totalPages: totalPages == 0 ? 1 : totalPages,
    limit: limit,
  );
});

class SelectedTransactionNotifier extends Notifier<Transaction?> {
  @override
  Transaction? build() => null;
  void set(Transaction? value) => state = value;
}
final selectedTransactionProvider = NotifierProvider<SelectedTransactionNotifier, Transaction?>(SelectedTransactionNotifier.new);

class IsTransactionLoadingNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool value) => state = value;
}
final isTransactionLoadingProvider = NotifierProvider<IsTransactionLoadingNotifier, bool>(IsTransactionLoadingNotifier.new);
