import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../routing/app_router.dart';
import '../services/supabase_service.dart';
import 'app_config.dart';

class LegalMetrologyAuditorApp extends StatefulWidget {
  const LegalMetrologyAuditorApp({super.key});

  @override
  State<LegalMetrologyAuditorApp> createState() => _LegalMetrologyAuditorAppState();
}

class _LegalMetrologyAuditorAppState extends State<LegalMetrologyAuditorApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    // After a restart (for example when the camera activity closed the app),
    // a restored officer session opens the home screen instead of login.
    final startAtHome = SupabaseService().currentProfile != null;
    return MaterialApp(
      title: AppConfig.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      initialRoute: startAtHome ? AppRouter.home : AppRouter.login,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
