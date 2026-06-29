import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/validators/validators.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/primary_button.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../../core/widgets/app_error_widget.dart';
import '../../../../core/widgets/skeleton_loader.dart';
import '../models/company_setting.dart';
import '../provider/company_setting_provider.dart';

class CompanySettingsPage extends ConsumerStatefulWidget {
  const CompanySettingsPage({super.key});

  @override
  ConsumerState<CompanySettingsPage> createState() => _CompanySettingsPageState();
}

class _CompanySettingsPageState extends ConsumerState<CompanySettingsPage> {
  final _formKey = GlobalKey<FormState>();

  final _companyNameController = TextEditingController();
  final _tradeNameController = TextEditingController();
  final _taxNumberController = TextEditingController();
  final _commercialRegistrationController = TextEditingController();
  final _phoneController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _websiteController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _currencyCodeController = TextEditingController();
  final _currencySymbolController = TextEditingController();
  final _decimalPlacesController = TextEditingController();
  final _dateFormatController = TextEditingController();
  final _timeZoneController = TextEditingController();
  final _languageCodeController = TextEditingController();
  final _printHeaderController = TextEditingController();
  final _printFooterController = TextEditingController();
  final _printTermsController = TextEditingController();

  CompanySetting? _currentSetting;
  String? _headerImageUrl;
  String? _footerImageUrl;
  bool _isUploadingHeader = false;
  bool _isUploadingFooter = false;

  @override
  void dispose() {
    _companyNameController.dispose();
    _tradeNameController.dispose();
    _taxNumberController.dispose();
    _commercialRegistrationController.dispose();
    _phoneController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _websiteController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    _postalCodeController.dispose();
    _currencyCodeController.dispose();
    _currencySymbolController.dispose();
    _decimalPlacesController.dispose();
    _dateFormatController.dispose();
    _timeZoneController.dispose();
    _languageCodeController.dispose();
    _printHeaderController.dispose();
    _printFooterController.dispose();
    _printTermsController.dispose();
    super.dispose();
  }

  void _populateForm(CompanySetting setting) {
    if (_currentSetting == setting) return;
    _currentSetting = setting;
    
    _companyNameController.text = setting.companyName;
    _tradeNameController.text = setting.tradeName ?? '';
    _taxNumberController.text = setting.taxNumber ?? '';
    _commercialRegistrationController.text = setting.commercialRegistration ?? '';
    _phoneController.text = setting.phone ?? '';
    _mobileController.text = setting.mobile ?? '';
    _emailController.text = setting.email ?? '';
    _websiteController.text = setting.website ?? '';
    _addressController.text = setting.address ?? '';
    _cityController.text = setting.city ?? '';
    _countryController.text = setting.country ?? '';
    _postalCodeController.text = setting.postalCode ?? '';
    _currencyCodeController.text = setting.currencyCode;
    _currencySymbolController.text = setting.currencySymbol;
    _decimalPlacesController.text = setting.decimalPlaces.toString();
    _dateFormatController.text = setting.dateFormat;
    _timeZoneController.text = setting.timeZone;
    _languageCodeController.text = setting.languageCode;
    _printHeaderController.text = setting.printHeaderText ?? '';
    _printFooterController.text = setting.printFooterText ?? '';
    _printTermsController.text = setting.printTermsText ?? '';
    _headerImageUrl = setting.printHeaderImageUrl;
    _footerImageUrl = setting.printFooterImageUrl;
  }

  Future<void> _pickAndUploadImage(bool isHeader) async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.image);
      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;

      setState(() {
        if (isHeader) {
          _isUploadingHeader = true;
        } else {
          _isUploadingFooter = true;
        }
      });

      final url = await StorageService.uploadImage(
        fileName: file.name,
        bytes: file.bytes,
      );

      setState(() {
        if (isHeader) {
          _headerImageUrl = url ?? _headerImageUrl;
          _isUploadingHeader = false;
        } else {
          _footerImageUrl = url ?? _footerImageUrl;
          _isUploadingFooter = false;
        }
      });
      
      if (url == null && mounted) {
        AppSnackbar.showError(context, 'فشل رفع الصورة');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          if (isHeader) _isUploadingHeader = false;
          else _isUploadingFooter = false;
        });
        AppSnackbar.showError(context, 'خطأ: $e');
      }
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;
    if (_currentSetting == null) return;

    final updatedSetting = _currentSetting!.copyWith(
      companyName: _companyNameController.text.trim(),
      tradeName: _tradeNameController.text.trim().isNotEmpty ? _tradeNameController.text.trim() : null,
      taxNumber: _taxNumberController.text.trim().isNotEmpty ? _taxNumberController.text.trim() : null,
      commercialRegistration: _commercialRegistrationController.text.trim().isNotEmpty ? _commercialRegistrationController.text.trim() : null,
      phone: _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
      mobile: _mobileController.text.trim().isNotEmpty ? _mobileController.text.trim() : null,
      email: _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
      website: _websiteController.text.trim().isNotEmpty ? _websiteController.text.trim() : null,
      address: _addressController.text.trim().isNotEmpty ? _addressController.text.trim() : null,
      city: _cityController.text.trim().isNotEmpty ? _cityController.text.trim() : null,
      country: _countryController.text.trim().isNotEmpty ? _countryController.text.trim() : null,
      postalCode: _postalCodeController.text.trim().isNotEmpty ? _postalCodeController.text.trim() : null,
      currencyCode: _currencyCodeController.text.trim(),
      currencySymbol: _currencySymbolController.text.trim(),
      decimalPlaces: int.tryParse(_decimalPlacesController.text) ?? 2,
      dateFormat: _dateFormatController.text.trim(),
      timeZone: _timeZoneController.text.trim(),
      languageCode: _languageCodeController.text.trim(),
      printHeaderText: _printHeaderController.text.trim().isNotEmpty ? _printHeaderController.text.trim() : null,
      printFooterText: _printFooterController.text.trim().isNotEmpty ? _printFooterController.text.trim() : null,
      printTermsText: _printTermsController.text.trim().isNotEmpty ? _printTermsController.text.trim() : null,
      printHeaderImageUrl: _headerImageUrl,
      printFooterImageUrl: _footerImageUrl,
    );

    await ref.read(companySettingProvider.notifier).updateSettings(updatedSetting);
    
    if (mounted) {
      final state = ref.read(companySettingProvider);
      if (state.hasError) {
        AppSnackbar.showError(context, state.error.toString());
      } else {
        AppSnackbar.showSuccess(context, 'تم حفظ الإعدادات بنجاح');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(companySettingProvider);

    return AppPage(
      child: Column(
        children: [
          PageHeader(
            title: 'إعدادات الشركة',
            actionButton: !settingsAsync.isLoading
                ? PrimaryButton(
                    label: 'حفظ',
                    icon: Icons.save,
                    onPressed: _saveSettings,
                  )
                : null,
          ),
          Expanded(
            child: settingsAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(24),
          itemCount: 10,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (_, __) => const SkeletonLoader(width: double.infinity, height: 48),
        ),
        error: (e, st) => AppErrorWidget(
          message: e.toString(),
          onRetry: () => ref.invalidate(companySettingProvider),
        ),
        data: (setting) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _populateForm(setting);
          });

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('المعلومات الأساسية', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _companyNameController,
                          labelText: 'اسم الشركة',
                          validator: Validators.required,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppTextField(
                          controller: _tradeNameController,
                          labelText: 'الاسم التجاري',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _taxNumberController,
                          labelText: 'الرقم الضريبي',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppTextField(
                          controller: _commercialRegistrationController,
                          labelText: 'السجل التجاري',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text('معلومات التواصل', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _phoneController,
                          labelText: 'الهاتف',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppTextField(
                          controller: _mobileController,
                          labelText: 'الجوال',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _emailController,
                          labelText: 'البريد الإلكتروني',
                          validator: (val) {
                            if (val == null || val.isEmpty) return null;
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(val)) {
                              return 'بريد إلكتروني غير صالح';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppTextField(
                          controller: _websiteController,
                          labelText: 'الموقع الإلكتروني',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text('العنوان', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _addressController,
                    labelText: 'العنوان بالتفصيل',
                    isMultiline: true,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _cityController,
                          labelText: 'المدينة',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppTextField(
                          controller: _countryController,
                          labelText: 'البلد',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppTextField(
                          controller: _postalCodeController,
                          labelText: 'الرمز البريدي',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text('إعدادات النظام', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _currencyCodeController,
                          labelText: 'رمز العملة',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppTextField(
                          controller: _currencySymbolController,
                          labelText: 'علامة العملة',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppTextField(
                          controller: _decimalPlacesController,
                          labelText: 'الخانات العشرية',
                          isNumber: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _dateFormatController,
                          labelText: 'صيغة التاريخ',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppTextField(
                          controller: _timeZoneController,
                          labelText: 'المنطقة الزمنية',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AppTextField(
                          controller: _languageCodeController,
                          labelText: 'رمز اللغة',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text('إعدادات الطباعة والتقارير', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: AppTextField(
                          controller: _printHeaderController,
                          labelText: 'النص المطبوع في الترويسة (Header Kleesha)',
                          isMultiline: true,
                          maxLines: 3,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('صورة الترويسة (اختياري)'),
                            const SizedBox(height: 8),
                            if (_headerImageUrl != null)
                              Container(
                                height: 80,
                                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
                                child: Image.network(_headerImageUrl!, fit: BoxFit.contain),
                              ),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              onPressed: _isUploadingHeader ? null : () => _pickAndUploadImage(true),
                              icon: _isUploadingHeader ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.image),
                              label: const Text('اختر صورة للترويسة'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: AppTextField(
                          controller: _printFooterController,
                          labelText: 'النص المطبوع في التذييل (Footer Kleesha)',
                          isMultiline: true,
                          maxLines: 3,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('صورة التذييل (اختياري)'),
                            const SizedBox(height: 8),
                            if (_footerImageUrl != null)
                              Container(
                                height: 80,
                                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
                                child: Image.network(_footerImageUrl!, fit: BoxFit.contain),
                              ),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              onPressed: _isUploadingFooter ? null : () => _pickAndUploadImage(false),
                              icon: _isUploadingFooter ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.image),
                              label: const Text('اختر صورة للتذييل'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _printTermsController,
                    labelText: 'الشروط والأحكام (Terms Kleesha)',
                    isMultiline: true,
                    maxLines: 5,
                  ),
                ],
              ),
            ),
          );
        },
      ),
      ),
      ],
    ),
    );
  }
}
