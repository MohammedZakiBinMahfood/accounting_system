import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/search_field.dart';
import '../provider/customer_provider.dart';

class CustomerSearch extends ConsumerWidget {
  const CustomerSearch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initialQuery = ref.watch(customerSearchQueryProvider);
    final isLoading = ref.watch(customersListProvider).isLoading;

    return SearchField(
      initialValue: initialQuery,
      isLoading: isLoading,
      hintText: 'البحث عن العملاء...',
      onChanged: (query) {
        ref.read(customerCurrentPageProvider.notifier).set(1);
        ref.read(customerSearchQueryProvider.notifier).set(query);
      },
    );
  }
}
