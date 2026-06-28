import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../services/base_repository.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return SupabaseService.instance.client;
});

final baseRepositoryProvider = Provider<BaseRepository>((ref) {
  return const BaseRepository();
});
