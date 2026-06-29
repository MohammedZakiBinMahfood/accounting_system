import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_providers.dart';
import '../models/audit_log.dart';
import '../repository/audit_repository.dart';

final auditRepositoryProvider = Provider<AuditRepository>((ref) {
  return AuditRepository(ref.watch(supabaseClientProvider));
});

class AuditFilterState {
  final String query;
  final String? userId;
  final String? action;
  final String? entity;
  final DateTime? startDate;
  final DateTime? endDate;

  AuditFilterState({
    this.query = '',
    this.userId,
    this.action,
    this.entity,
    this.startDate,
    this.endDate,
  });

  AuditFilterState copyWith({
    String? query,
    String? userId,
    String? action,
    String? entity,
    DateTime? startDate,
    DateTime? endDate,
    bool clearUserId = false,
    bool clearAction = false,
    bool clearEntity = false,
    bool clearStartDate = false,
    bool clearEndDate = false,
  }) {
    return AuditFilterState(
      query: query ?? this.query,
      userId: clearUserId ? null : (userId ?? this.userId),
      action: clearAction ? null : (action ?? this.action),
      entity: clearEntity ? null : (entity ?? this.entity),
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
    );
  }
}

class AuditFilterNotifier extends Notifier<AuditFilterState> {
  @override
  AuditFilterState build() => AuditFilterState();

  void setQuery(String query) => state = state.copyWith(query: query);
  void setUserId(String? userId) => state = state.copyWith(userId: userId, clearUserId: userId == null);
  void setAction(String? action) => state = state.copyWith(action: action, clearAction: action == null);
  void setEntity(String? entity) => state = state.copyWith(entity: entity, clearEntity: entity == null);
  void setDateRange(DateTime? start, DateTime? end) => state = state.copyWith(
    startDate: start,
    endDate: end,
    clearStartDate: start == null,
    clearEndDate: end == null,
  );
  void reset() => state = AuditFilterState();
}

final auditFilterProvider = NotifierProvider<AuditFilterNotifier, AuditFilterState>(AuditFilterNotifier.new);

class AuditPageNotifier extends Notifier<int> {
  @override
  int build() => 1;
  void set(int page) => state = page;
}
final auditPageProvider = NotifierProvider<AuditPageNotifier, int>(AuditPageNotifier.new);

final auditLogsProvider = FutureProvider<List<AuditLog>>((ref) async {
  final filters = ref.watch(auditFilterProvider);
  final page = ref.watch(auditPageProvider);
  final repo = ref.watch(auditRepositoryProvider);
  
  final limit = 50;
  final offset = (page - 1) * limit;

  final result = await repo.getLogs(
    limit: limit,
    offset: offset,
    search: filters.query,
    userId: filters.userId,
    action: filters.action,
    entity: filters.entity,
    startDate: filters.startDate,
    endDate: filters.endDate,
  );

  if (result.isFailure) {
    throw Exception(result.failure?.message ?? 'حدث خطأ غير معروف');
  }

  return result.data ?? [];
});
