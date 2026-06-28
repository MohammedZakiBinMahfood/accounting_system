import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/validators/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../models/transaction.dart';
import '../provider/transaction_provider.dart';
import '../../customers/provider/customer_provider.dart';

class FormCustomerIdNotifier extends Notifier<int?> {
  @override
  int? build() => null;
  void set(int? val) => state = val;
}
final formCustomerIdProvider = NotifierProvider<FormCustomerIdNotifier, int?>(FormCustomerIdNotifier.new);

class FormTypeNotifier extends Notifier<String> {
  @override
  String build() => 'Credit';
  void set(String val) => state = val;
}
final formTypeProvider = NotifierProvider<FormTypeNotifier, String>(FormTypeNotifier.new);

class FormDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();
  void set(DateTime val) => state = val;
}
final formDateProvider = NotifierProvider<FormDateNotifier, DateTime>(FormDateNotifier.new);

class TransactionFormDialog extends ConsumerStatefulWidget {
  const TransactionFormDialog({super.key});

  @override
  ConsumerState<TransactionFormDialog> createState() => _TransactionFormDialogState();
}

class _TransactionFormDialogState extends ConsumerState<TransactionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    final selectedTransaction = ref.read(selectedTransactionProvider);
    
    if (selectedTransaction != null) {
      _amountController = TextEditingController(text: selectedTransaction.total.abs().toString());
      _descriptionController = TextEditingController(text: selectedTransaction.details);
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(formCustomerIdProvider.notifier).set(selectedTransaction.customerId);
        ref.read(formTypeProvider.notifier).set(selectedTransaction.total >= 0 ? 'Credit' : 'Debit');
        ref.read(formDateProvider.notifier).set(selectedTransaction.transactionDate);
      });
    } else {
      _amountController = TextEditingController();
      _descriptionController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final customerId = ref.read(formCustomerIdProvider);
    if (customerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء اختيار العميل')),
      );
      return;
    }

    ref.read(isTransactionLoadingProvider.notifier).set(true);
    final repository = ref.read(transactionRepositoryProvider);
    final selectedTransaction = ref.read(selectedTransactionProvider);
    final selectedType = ref.read(formTypeProvider);
    final selectedDate = ref.read(formDateProvider);

    try {
      final amount = double.parse(_amountController.text.trim());
      final total = selectedType == 'Credit' ? amount : -amount;

      if (selectedTransaction == null) {
        final newTransaction = Transaction(
          id: 0,
          customerId: customerId,
          currencyId: 1, // Default currency
          transactionDate: selectedDate,
          details: _descriptionController.text.trim(),
          price: amount,
          quantity: 1,
          total: total,
        );
        final result = await repository.create(newTransaction);
        if (result.isFailure) throw Exception(result.failure?.message);
      } else {
        final updatedTransaction = selectedTransaction.copyWith(
          customerId: customerId,
          transactionDate: selectedDate,
          details: _descriptionController.text.trim(),
          price: amount,
          total: total,
        );
        final result = await repository.update(updatedTransaction);
        if (result.isFailure) throw Exception(result.failure?.message);
      }
      ref.invalidate(transactionsListProvider);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في حفظ المعاملة: $e')),
        );
      }
    } finally {
      ref.read(isTransactionLoadingProvider.notifier).set(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(isTransactionLoadingProvider);
    final isEdit = ref.watch(selectedTransactionProvider) != null;
    final customersAsync = ref.watch(customersListProvider);

    final selectedCustomerId = ref.watch(formCustomerIdProvider);
    final selectedType = ref.watch(formTypeProvider);
    final selectedDate = ref.watch(formDateProvider);

    return AlertDialog(
      title: Text(isEdit ? 'تعديل المعاملة' : 'إضافة معاملة'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              customersAsync.when(
                data: (state) {
                  return DropdownButtonFormField<int>(
                    initialValue: selectedCustomerId,
                    decoration: const InputDecoration(labelText: 'العميل'),
                    items: state.customers.map((customer) {
                      return DropdownMenuItem<int>(
                        value: customer.id,
                        child: Text(customer.name),
                      );
                    }).toList(),
                    onChanged: isLoading ? null : (val) => ref.read(formCustomerIdProvider.notifier).set(val),
                    validator: (val) => val == null ? 'الرجاء اختيار العميل' : null,
                  );
                },
                loading: () => const CircularProgressIndicator(),
                error: (e, s) => Text('خطأ في تحميل العملاء: $e'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedType,
                decoration: const InputDecoration(labelText: 'النوع'),
                items: const [
                  DropdownMenuItem(value: 'Credit', child: Text('دائن')),
                  DropdownMenuItem(value: 'Debit', child: Text('مدين')),
                ],
                onChanged: isLoading ? null : (val) {
                  if (val != null) ref.read(formTypeProvider.notifier).set(val);
                },
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today),
                label: Text('تاريخ المعاملة: ${selectedDate.toIso8601String().split('T').first}'),
                onPressed: isLoading ? null : () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) {
                    ref.read(formDateProvider.notifier).set(date);
                  }
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _amountController,
                labelText: 'المبلغ',
                validator: (val) {
                  final req = Validators.required(val);
                  if (req != null) return req;
                  final amount = double.tryParse(val!);
                  if (amount == null || amount <= 0) return 'المبلغ يجب أن يكون أكبر من 0';
                  return null;
                },
                readOnly: isLoading,
                isNumber: true,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _descriptionController,
                labelText: 'التفاصيل',
                validator: Validators.required,
                readOnly: isLoading,
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
      actions: [
        SecondaryButton(
          onPressed: isLoading ? null : () => Navigator.of(context).pop(),
          label: 'إلغاء',
        ),
        PrimaryButton(
          onPressed: _save,
          label: 'حفظ',
          isLoading: isLoading,
        ),
      ],
    );
  }
}
