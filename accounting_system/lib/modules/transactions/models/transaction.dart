import 'package:equatable/equatable.dart';
import '../../../../core/models/entity_payload.dart';

class Transaction extends Equatable implements EntityPayload {
  final int id;
  final int customerId;
  final int currencyId;
  final DateTime transactionDate;
  final String details;
  final double price;
  final double? quantity;
  final double total;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Transaction({
    required this.id,
    required this.customerId,
    required this.currencyId,
    required this.transactionDate,
    required this.details,
    required this.price,
    this.quantity,
    required this.total,
    this.createdAt,
    this.updatedAt,
  });

  Transaction copyWith({
    int? id,
    int? customerId,
    int? currencyId,
    DateTime? transactionDate,
    String? details,
    double? price,
    double? quantity,
    double? total,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      currencyId: currencyId ?? this.currencyId,
      transactionDate: transactionDate ?? this.transactionDate,
      details: details ?? this.details,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      total: total ?? this.total,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, dynamic> toInsertPayload() {
    return {
      'customer_id': customerId,
      'currency_id': currencyId,
      'transaction_date': transactionDate.toIso8601String().split('T').first,
      'details': details,
      'price': price,
      if (quantity != null) 'quantity': quantity,
      'total': total,
    };
  }

  @override
  Map<String, dynamic> toUpdatePayload() {
    return {
      'customer_id': customerId,
      'currency_id': currencyId,
      'transaction_date': transactionDate.toIso8601String().split('T').first,
      'details': details,
      'price': price,
      if (quantity != null) 'quantity': quantity,
      'total': total,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as int? ?? 0,
      customerId: map['customer_id'] as int? ?? 0,
      currencyId: map['currency_id'] as int? ?? 0,
      transactionDate: map['transaction_date'] != null ? DateTime.parse(map['transaction_date'].toString()) : DateTime.now(),
      details: map['details'] as String? ?? '',
      price: double.tryParse(map['price'].toString()) ?? 0.0,
      quantity: map['quantity'] != null ? double.tryParse(map['quantity'].toString()) : null,
      total: double.tryParse(map['total'].toString()) ?? 0.0,
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at'].toString()) : null,
      updatedAt: map['updated_at'] != null ? DateTime.tryParse(map['updated_at'].toString()) : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        customerId,
        currencyId,
        transactionDate,
        details,
        price,
        quantity,
        total,
        createdAt,
        updatedAt,
      ];
}
