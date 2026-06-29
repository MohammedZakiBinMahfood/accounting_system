import 'package:equatable/equatable.dart';

class AuditLog extends Equatable {
  final String id;
  final String userId;
  final String? userEmail;
  final String action;
  final String entity;
  final String? entityId;
  final String? description;
  final Map<String, dynamic>? oldData;
  final Map<String, dynamic>? newData;
  final String? ipAddress;
  final String? userAgent;
  final DateTime createdAt;

  const AuditLog({
    required this.id,
    required this.userId,
    this.userEmail,
    required this.action,
    required this.entity,
    this.entityId,
    this.description,
    this.oldData,
    this.newData,
    this.ipAddress,
    this.userAgent,
    required this.createdAt,
  });

  factory AuditLog.fromMap(Map<String, dynamic> map) {
    return AuditLog(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      userEmail: map['user_email'] as String?,
      action: map['action'] as String,
      entity: map['entity'] as String,
      entityId: map['entity_id'] as String?,
      description: map['description'] as String?,
      oldData: map['old_data'] as Map<String, dynamic>?,
      newData: map['new_data'] as Map<String, dynamic>?,
      ipAddress: map['ip_address'] as String?,
      userAgent: map['user_agent'] as String?,
      createdAt: DateTime.parse(map['created_at'].toString()),
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        userEmail,
        action,
        entity,
        entityId,
        description,
        oldData,
        newData,
        ipAddress,
        userAgent,
        createdAt,
      ];
}
