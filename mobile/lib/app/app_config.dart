/// Environment and runtime configuration for Legal Metrology Packaging Auditor
class AppConfig {
  static const String appTitle = 'Legal Metrology Packaging Auditor';
  static const String appVersion = '7.0.0 (2026 Edition)';
  static const String problemStatementId = 'SEVA-FIRST-2026';
  static const String ruleConfigVersion = '2026-09-07-v7';
  static const String cvModelVersion = 'yolov8n-rdd-v1-fp16';
  static const String cvModelSha256 = 'fed290ec09774ef62754c3ea7c3751f1fe25e64bb055173d0076bddba09cb84e';

  // Control-room backend URL. The old VPS is dead; the Cloudflare Worker
  // serves the same /api/tasks, /api/audits and /api/notifications routes.
  // Override for local tests with: --dart-define=VPS_BASE_URL=http://10.0.2.2:8788
  static const String vpsBaseUrl = String.fromEnvironment(
    'VPS_BASE_URL',
    defaultValue: 'https://legalmetrology-control-room.renu8059r.workers.dev',
  );

  // Supabase Configuration
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://mkqzkschlajjfhyivrkd.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_el6SDZETWsK6CZqJ_RHPRg_jITQme9Y',
  );

  // On-Device AI (true = on-device TFLite first, false = VPS only)
  // On emulators (x86_64), set to false — TFLite native lib crashes on x86.
  // On real phones (ARM), set to true for on-device supreme mode.
  static const bool useOnDeviceAi = bool.fromEnvironment('USE_ON_DEVICE_AI', defaultValue: true);

  // Calibration standard (₹10 coin nominal standard)
  static const double r10NominalDiameterMm = 27.00;
  static const double measurementUncertaintyMm = 0.30;
  static const double borderlineThresholdMm = 0.30;
}
