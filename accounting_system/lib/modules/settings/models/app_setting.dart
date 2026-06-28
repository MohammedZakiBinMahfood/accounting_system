import 'package:equatable/equatable.dart';

class AppSetting extends Equatable {
  final int id;
  final String? companyName;
  final String? companyPhone;
  final String? companyAddress;
  final String? reportFooter;

  const AppSetting({
    required this.id,
    this.companyName,
    this.companyPhone,
    this.companyAddress,
    this.reportFooter,
  });

  AppSetting copyWith({
    int? id,
    String? companyName,
    String? companyPhone,
    String? companyAddress,
    String? reportFooter,
  }) {
    return AppSetting(
      id: id ?? this.id,
      companyName: companyName ?? this.companyName,
      companyPhone: companyPhone ?? this.companyPhone,
      companyAddress: companyAddress ?? this.companyAddress,
      reportFooter: reportFooter ?? this.reportFooter,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != 0) 'id': id,
      if (companyName != null) 'company_name': companyName,
      if (companyPhone != null) 'company_phone': companyPhone,
      if (companyAddress != null) 'company_address': companyAddress,
      if (reportFooter != null) 'report_footer': reportFooter,
    };
  }

  factory AppSetting.fromMap(Map<String, dynamic> map) {
    return AppSetting(
      id: map['id'] as int? ?? 0,
      companyName: map['company_name'] as String?,
      companyPhone: map['company_phone'] as String?,
      companyAddress: map['company_address'] as String?,
      reportFooter: map['report_footer'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        companyName,
        companyPhone,
        companyAddress,
        reportFooter,
      ];
}
