import 'package:equatable/equatable.dart';
import '../../../../core/models/entity_payload.dart';

class CompanySetting extends Equatable implements EntityPayload {
  final int id;
  final String companyName;
  final String? tradeName;
  final String? taxNumber;
  final String? commercialRegistration;
  final String? phone;
  final String? mobile;
  final String? email;
  final String? website;
  final String? address;
  final String? city;
  final String? country;
  final String? postalCode;
  final String? logoUrl;
  final String currencyCode;
  final String currencySymbol;
  final int decimalPlaces;
  final String dateFormat;
  final String timeZone;
  final String languageCode;
  final DateTime? fiscalYearStart;
  final bool maintenanceMode;
  final bool allowDelete;
  final String? printHeaderText;
  final String? printFooterText;
  final String? printTermsText;
  final String? printHeaderImageUrl;
  final String? printFooterImageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CompanySetting({
    required this.id,
    required this.companyName,
    this.tradeName,
    this.taxNumber,
    this.commercialRegistration,
    this.phone,
    this.mobile,
    this.email,
    this.website,
    this.address,
    this.city,
    this.country,
    this.postalCode,
    this.logoUrl,
    this.currencyCode = 'SAR',
    this.currencySymbol = '﷼',
    this.decimalPlaces = 2,
    this.dateFormat = 'yyyy-MM-dd',
    this.timeZone = 'Asia/Riyadh',
    this.languageCode = 'ar',
    this.fiscalYearStart,
    this.maintenanceMode = false,
    this.allowDelete = false,
    this.printHeaderText,
    this.printFooterText,
    this.printTermsText,
    this.printHeaderImageUrl,
    this.printFooterImageUrl,
    this.createdAt,
    this.updatedAt,
  });

  CompanySetting copyWith({
    int? id,
    String? companyName,
    String? tradeName,
    String? taxNumber,
    String? commercialRegistration,
    String? phone,
    String? mobile,
    String? email,
    String? website,
    String? address,
    String? city,
    String? country,
    String? postalCode,
    String? logoUrl,
    String? currencyCode,
    String? currencySymbol,
    int? decimalPlaces,
    String? dateFormat,
    String? timeZone,
    String? languageCode,
    DateTime? fiscalYearStart,
    bool? maintenanceMode,
    bool? allowDelete,
    String? printHeaderText,
    String? printFooterText,
    String? printTermsText,
    String? printHeaderImageUrl,
    String? printFooterImageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CompanySetting(
      id: id ?? this.id,
      companyName: companyName ?? this.companyName,
      tradeName: tradeName ?? this.tradeName,
      taxNumber: taxNumber ?? this.taxNumber,
      commercialRegistration: commercialRegistration ?? this.commercialRegistration,
      phone: phone ?? this.phone,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      website: website ?? this.website,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      logoUrl: logoUrl ?? this.logoUrl,
      currencyCode: currencyCode ?? this.currencyCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      decimalPlaces: decimalPlaces ?? this.decimalPlaces,
      dateFormat: dateFormat ?? this.dateFormat,
      timeZone: timeZone ?? this.timeZone,
      languageCode: languageCode ?? this.languageCode,
      fiscalYearStart: fiscalYearStart ?? this.fiscalYearStart,
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
      allowDelete: allowDelete ?? this.allowDelete,
      printHeaderText: printHeaderText ?? this.printHeaderText,
      printFooterText: printFooterText ?? this.printFooterText,
      printTermsText: printTermsText ?? this.printTermsText,
      printHeaderImageUrl: printHeaderImageUrl ?? this.printHeaderImageUrl,
      printFooterImageUrl: printFooterImageUrl ?? this.printFooterImageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory CompanySetting.fromMap(Map<String, dynamic> map) {
    return CompanySetting(
      id: map['id'] as int? ?? 1,
      companyName: map['company_name'] as String? ?? 'شركتي',
      tradeName: map['trade_name'] as String?,
      taxNumber: map['tax_number'] as String?,
      commercialRegistration: map['commercial_registration'] as String?,
      phone: map['phone'] as String?,
      mobile: map['mobile'] as String?,
      email: map['email'] as String?,
      website: map['website'] as String?,
      address: map['address'] as String?,
      city: map['city'] as String?,
      country: map['country'] as String?,
      postalCode: map['postal_code'] as String?,
      logoUrl: map['logo_url'] as String?,
      currencyCode: map['currency_code'] as String? ?? 'SAR',
      currencySymbol: map['currency_symbol'] as String? ?? '﷼',
      decimalPlaces: map['decimal_places'] as int? ?? 2,
      dateFormat: map['date_format'] as String? ?? 'yyyy-MM-dd',
      timeZone: map['time_zone'] as String? ?? 'Asia/Riyadh',
      languageCode: map['language_code'] as String? ?? 'ar',
      fiscalYearStart: map['fiscal_year_start'] != null ? DateTime.tryParse(map['fiscal_year_start'].toString()) : null,
      maintenanceMode: map['maintenance_mode'] as bool? ?? false,
      allowDelete: map['allow_delete'] as bool? ?? false,
      printHeaderText: map['print_header_text'] as String?,
      printFooterText: map['print_footer_text'] as String?,
      printTermsText: map['print_terms_text'] as String?,
      printHeaderImageUrl: map['print_header_image_url'] as String?,
      printFooterImageUrl: map['print_footer_image_url'] as String?,
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at'].toString()) : null,
      updatedAt: map['updated_at'] != null ? DateTime.tryParse(map['updated_at'].toString()) : null,
    );
  }

  @override
  Map<String, dynamic> toInsertPayload() {
    return {
      'company_name': companyName,
      if (tradeName != null) 'trade_name': tradeName,
      if (taxNumber != null) 'tax_number': taxNumber,
      if (commercialRegistration != null) 'commercial_registration': commercialRegistration,
      if (phone != null) 'phone': phone,
      if (mobile != null) 'mobile': mobile,
      if (email != null) 'email': email,
      if (website != null) 'website': website,
      if (address != null) 'address': address,
      if (city != null) 'city': city,
      if (country != null) 'country': country,
      if (postalCode != null) 'postal_code': postalCode,
      if (logoUrl != null) 'logo_url': logoUrl,
      'currency_code': currencyCode,
      'currency_symbol': currencySymbol,
      'decimal_places': decimalPlaces,
      'date_format': dateFormat,
      'time_zone': timeZone,
      'language_code': languageCode,
      if (fiscalYearStart != null) 'fiscal_year_start': fiscalYearStart?.toIso8601String().split('T').first,
      'maintenance_mode': maintenanceMode,
      'allow_delete': allowDelete,
      if (printHeaderText != null) 'print_header_text': printHeaderText,
      if (printFooterText != null) 'print_footer_text': printFooterText,
      if (printTermsText != null) 'print_terms_text': printTermsText,
      if (printHeaderImageUrl != null) 'print_header_image_url': printHeaderImageUrl,
      if (printFooterImageUrl != null) 'print_footer_image_url': printFooterImageUrl,
    };
  }

  @override
  Map<String, dynamic> toUpdatePayload() {
    return toInsertPayload();
  }

  @override
  List<Object?> get props => [
        id,
        companyName,
        tradeName,
        taxNumber,
        commercialRegistration,
        phone,
        mobile,
        email,
        website,
        address,
        city,
        country,
        postalCode,
        logoUrl,
        currencyCode,
        currencySymbol,
        decimalPlaces,
        dateFormat,
        timeZone,
        languageCode,
        fiscalYearStart,
        maintenanceMode,
        allowDelete,
        printHeaderText,
        printFooterText,
        printTermsText,
        printHeaderImageUrl,
        printFooterImageUrl,
        createdAt,
        updatedAt,
      ];
}
