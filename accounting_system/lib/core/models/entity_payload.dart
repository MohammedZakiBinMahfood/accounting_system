abstract class EntityPayload {
  /// The payload sent during an INSERT operation. Must omit generated columns like [id] and [createdAt].
  Map<String, dynamic> toInsertPayload();

  /// The payload sent during an UPDATE operation. Must omit [id] and [createdAt].
  Map<String, dynamic> toUpdatePayload();
}
