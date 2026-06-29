import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/validators/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/services/snackbar_service.dart';
import '../models/customer.dart';
import '../provider/customer_provider.dart';

class CustomerFormDialog extends ConsumerStatefulWidget {
  const CustomerFormDialog({super.key});

  @override
  ConsumerState<CustomerFormDialog> createState() => _CustomerFormDialogState();
}

class _CustomerFormDialogState extends ConsumerState<CustomerFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final selectedCustomer = ref.read(selectedCustomerProvider);
    _nameController = TextEditingController(text: selectedCustomer?.name ?? '');
    _phoneController = TextEditingController(text: selectedCustomer?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  bool _isLoading = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final repository = ref.read(customerRepositoryProvider);
    final selectedCustomer = ref.read(selectedCustomerProvider);

    try {
      if (selectedCustomer == null) {
        final newCustomer = Customer(
          id: 0,
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
        );
        final result = await repository.create(newCustomer);
        if (result.isFailure) throw Exception(result.failure?.message);
      } else {
        final updatedCustomer = selectedCustomer.copyWith(
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
        );
        final result = await repository.update(updatedCustomer);
        if (result.isFailure) throw Exception(result.failure?.message);
      }
      ref.invalidate(customersListProvider);
      if (mounted) {
        Navigator.of(context).pop();
        AppSnackbar.showSuccess(context, 'تم حفظ العميل بنجاح');
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, 'خطأ في حفظ العميل: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = ref.watch(selectedCustomerProvider) != null;

    return AlertDialog(
      title: Text(isEdit ? 'تعديل العميل' : 'إضافة عميل'),
      content: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: _nameController,
                labelText: 'الاسم',
                validator: Validators.required,
                readOnly: _isLoading,
                autofocus: true,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _phoneController,
                labelText: 'رقم الجوال',
                validator: Validators.phone,
                readOnly: _isLoading,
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
