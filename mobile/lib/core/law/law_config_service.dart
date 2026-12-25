import '../constants/legal_constants.dart';

/// Versioned Law Configuration Service (v7.0 2026 Edition)
/// Centralizes legal tables, Jan Vishwas 2026 penalty indexation, and Remote Config caching.
class LawConfigService {
  static final LawConfigService _instance = LawConfigService._internal();
  factory LawConfigService() => _instance;
  LawConfigService._internal();

  String _currentVersion = '2026-09-07-v7';
  String get currentVersion => _currentVersion;

  double _borderlineThresholdMm = 0.30;
  double get borderlineThresholdMm => _borderlineThresholdMm;

  double _r10NominalDiameterMm = 27.00;
  double get r10NominalDiameterMm => _r10NominalDiameterMm;

  /// Update / Sync legal tables dynamically from central Remote Config
  void updateConfig({
    required String newVersion,
    double? newBorderlineMm,
    double? newR10DiameterMm,
  }) {
    _currentVersion = newVersion;
    if (newBorderlineMm != null) _borderlineThresholdMm = newBorderlineMm;
    if (newR10DiameterMm != null) _r10NominalDiameterMm = newR10DiameterMm;
  }

  /// Exports full legal configuration metadata dictionary for evidence lock stamping
  Map<String, dynamic> exportConfigMetadata() {
    return {
      'laws_version': _currentVersion,
      'rule7_table1_rows': 5,
      'first_schedule_table1_rows': 9,
      'language_rule': 'Rule 9(4): Hindi (Devanagari) OR English',
      'banned_qty_words': LegalConstants.bannedQuantityWords,
      'jan_vishwas_2026_indexed': true,
      'borderline_band_mm': _borderlineThresholdMm,
      'r10_reference_diameter_mm': _r10NominalDiameterMm,
    };
  }
}
