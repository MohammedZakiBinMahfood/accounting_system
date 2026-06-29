import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/validators/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/services/snackbar_service.dart';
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
  late final TextEditingController _priceController;
  late final TextEditingController _quantityController;
  late final TextEditingController _totalController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    final selectedTransaction = ref.read(selectedTransactionProvider);
    
    if (selectedTransaction != null) {
      _priceController = TextEditingController(text: selectedTransaction.price.toString());
      _quantityController = TextEditingController(text: selectedTransaction.quantity?.toString() ?? '1');
      _totalController = TextEditingController(text: selectedTransaction.total.abs().toString());
      _descriptionController = TextEditingController(text: selectedTransaction.details);
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(formCustomerIdProvider.notifier).set(selectedTransaction.customerId);
        ref.read(formTypeProvider.notifier).set(selectedTransaction.total >= 0 ? 'Credit' : 'Debit');
        ref.read(formDateProvider.notifier).set(selectedTransaction.transactionDate);
      });
    } else {
      _priceController = TextEditingController();
      _quantityController = TextEditingController(text: '1');
      _totalController = TextEditingController();
      _descriptionController = TextEditingController();
    }

    _priceController.addListener(_calculateTotal);
    _quantityController.addListener(_calculateTotal);
  }

  void _calculateTotal() {
    final price = double.tryParse(_priceController.text) ?? 0.0;
    final quantity = double.tryParse(_quantityController.text) ?? 1.0;
    final total = price * quantity;
    if (_totalController.text != total.toString()) {
      _totalController.text = total.toString();
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    _quantityController.dispose();
    _totalController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  bool _isLoading = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final customerId = ref.read(formCustomerIdProvider);
    if (customerId == null) {
      AppSnackbar.showWarning(context, 'الرجاء اختيار العميل');
      return;
    }

    setState(() => _isLoading = true);
    final repository = ref.read(transactionRepositoryProvider);
    final selectedTransaction = ref.read(selectedTransactionProvider);
    final selectedType = ref.read(formTypeProvider);
    final selectedDate = ref.read(formDateProvider);

    try {
      final price = double.parse(_priceController.text.trim());
      final qtyText = _quantityController.text.trim();
      final quantity = qtyText.isEmpty ? 1.0 : double.parse(qtyText);
      final computedTotal = price * quantity;
      
      final total = selectedType == 'Credit' ? computedTotal : -computedTotal;

      if (selectedTransaction == null) {
        final newTransaction = Transaction(
          id: 0,
          customerId: customerId,
          currencyId: 1, // Default currency
          transactionDate: selectedDate,
          details: _descriptionController.text.trim(),
          price: price,
          quantity: quantity,
          total: total,
        );
        final result = await repository.create(newTransaction);
        if (result.isFailure) throw Exception(result.failure?.message);
      } else {
        final updatedTransaction = selectedTransaction.copyWith(
          customerId: customerId,
          transactionDate: selectedDate,
          details: _descriptionController.text.trim(),
          price: price,
          quantity: quantity,
          total: total,
        );
        final result = await repository.update(updatedTransaction);
        if (result.isFailure) throw Exception(result.failure?.message);
      }
      ref.invalidate(transactionsListProvider);
      if (mounted) {
        Navigator.of(context).pop();
        AppSnackbar.showSuccess(context, 'تم حفظ المعاملة بنجاح');
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, 'خطأ في حفظ المعاملة: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = ref.watch(selectedTransactionProvider) != null;
    final customersAsync = ref.watch(customersListProvider);

    final selectedCustomerId = ref.watch(formCustomerIdProvider);
    final selectedType = ref.watch(formTypeProvider);
    final selectedDate = ref.watch(formDateProvider);

    return AlertDialog(
      title: Text(isEdit ? 'تعديل المعاملة' : 'إضافة معاملة'),
      content: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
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
                    onChanged: _isLoading ? null : (val) => ref.read(formCustomerIdProvider.notifier).set(val),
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
                onChanged: _isLoading ? null : (val) {
                  if (val != null) ref.read(formTypeProvider.notifier).set(val);
                },
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today),
                label: Text('تاريخ المعاملة: ${selectedDate.toIso8601String().split('T').first}'),
                onPressed: _isLoading ? null : () async {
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
                controller: _descriptionController,
                labelText: 'التفاصيل',
                validator: Validators.required,
                readOnly: _isLoading,
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: AppTextField(
                      controller: _priceController,
                      labelText: 'سعر الوحدة',
                      validator: (val) {
                        final req = Validators.required(val);
                        if (req != null) return req;
                        final amount = double.tryParse(val!);
                        if (amount == null || amount <= 0) return 'يجب أن يكون أكبر من 0';
                        return null;
                      },
                      readOnly: _isLoading,
                      isNumber: true,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: AppTextField(
                      controller: _quantityController,
                      labelText: 'الكمية',
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return null;
                        final qty = double.tryParse(val);
                        if (qty == null || qty <= 0) return 'الكمية غير صحيحة';
                        return null;
                      },
                      readOnly: _isLoading,
                      isNumber: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _totalController,
                labelText: 'الإجمالي (محسوب تلقائياً)',
                readOnly: true,
                isNumber: true,
              ),
            ],
          ),
        ),
      ),
      actions: [
        SecondaryButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          label: 'إلغاء',
        ),
        PrimaryButton(
          onPressed: _save,
          label: 'حفظ',
          isLoading: _isLoading,
        ),
      ],
    );
  }
}
