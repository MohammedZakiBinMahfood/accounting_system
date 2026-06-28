import 'package:equatable/equatable.dart';

class Currency extends Equatable {
  final int id;
  final String name;
  final String code;
  final String? symbol;
  final bool? isActive;

  const Currency({
    required this.id,
    required this.name,
    required this.code,
    this.symbol,
    this.isActive,
  });

  Currency copyWith({
    int? id,
    String? name,
    String? code,
    String? symbol,
    bool? isActive,
  }) {
    return Currency(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      symbol: symbol ?? this.symbol,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != 0) 'id': id,
      'name': name,
      'code': code,
      if (symbol != null) 'symbol': symbol,
      if (isActive != null) 'is_active': isActive,
    };
  }

  factory Currency.fromMap(Map<String, dynamic> map) {
    return Currency(
      id: map['id'] as int? ?? 0,
      name: map['name'] as String? ?? '',
      code: map['code'] as String? ?? '',
      symbol: map['symbol'] as String?,
      isActive: map['is_active'] as bool?,
    );
  }

  @override
  List<Object?> get props => [id, name, code, symbol, isActive];
}
