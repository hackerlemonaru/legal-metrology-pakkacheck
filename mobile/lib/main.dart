import 'package:flutter/material.dart';
import 'app/app.dart';
import 'services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase Client with graceful fallback
  await SupabaseService().initialize();

  runApp(const LegalMetrologyAuditorApp());
}
