import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_providers.dart';
import '../models/customer.dart';
import '../repository/customer_repository.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository(ref.watch(supabaseClientProvider));
});

class CustomerPaginationState {
  final List<Customer> customers;
  final int totalCount;
  final int currentPage;
  final int totalPages;
  final int limit;

  CustomerPaginationState({
    required this.customers,
    required this.totalCount,
    required this.currentPage,
    required this.totalPages,
    required this.limit,
  });
}

class CustomerCurrentPageNotifier extends Notifier<int> {
  @override
  int build() => 1;
  void set(int page) => state = page;
}
final customerCurrentPageProvider = NotifierProvider<CustomerCurrentPageNotifier, int>(CustomerCurrentPageNotifier.new);

final customersListProvider = FutureProvider<CustomerPaginationState>((ref) async {
  final repository = ref.watch(customerRepositoryProvider);
  final query = ref.watch(customerSearchQueryProvider);
  final page = ref.watch(customerCurrentPageProvider);
  final limit = 10;

  final result = await repository.getPaginated(page, limit, query);
  if (result.isFailure) {
    throw Exception(result.failure?.message);
  }

  final map = result.data!;
  final data = map['data'] as List<Customer>;
  final count = map['count'] as int;
  final totalPages = (count / limit).ceil();

  return CustomerPaginationState(
    customers: data,
    totalCount: count,
    currentPage: page,
    totalPages: totalPages == 0 ? 1 : totalPages,
    limit: limit,
  );
});

class SelectedCustomerNotifier extends Notifier<Customer?> {
  @override
  Customer? build() => null;
  void set(Customer? value) => state = value;
}
final selectedCustomerProvider = NotifierProvider<SelectedCustomerNotifier, Customer?>(SelectedCustomerNotifier.new);

class IsCustomerLoadingNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool value) => state = value;
}
final isCustomerLoadingProvider = NotifierProvider<IsCustomerLoadingNotifier, bool>(IsCustomerLoadingNotifier.new);

class CustomerSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String value) => state = value;
}
final customerSearchQueryProvider = NotifierProvider<CustomerSearchQueryNotifier, String>(CustomerSearchQueryNotifier.new);
