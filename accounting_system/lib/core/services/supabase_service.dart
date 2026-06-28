import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseService {
  SupabaseService._privateConstructor();
  static final SupabaseService instance = SupabaseService._privateConstructor();

  late final SupabaseClient _client;

  Future<void> initialize() async {
    final url = dotenv.env['SUPABASE_URL'];
    final anonKey = dotenv.env['SUPABASE_ANON_KEY'];

    if (url == null || anonKey == null) {
      throw Exception('Missing Supabase configuration in .env');
    }

    await Supabase.initialize(
      url: url,
      publishableKey: anonKey,
    );
    _client = Supabase.instance.client;
  }

  SupabaseClient get client => _client;
}
