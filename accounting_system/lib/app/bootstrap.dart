import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../core/services/supabase_service.dart';
import 'app.dart';

Future<void> bootstrap() async {
  await dotenv.load(fileName: ".env");

  // Initialize Supabase
  await SupabaseService.instance.initialize();

  // Initialize localization (future-ready)
  // TODO: Add localization initialization here

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}
