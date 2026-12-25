/// Authoritative Legal Metrology (Packaged Commodities) Rules, 2011 Constants
/// Verified against GSR 629(E) (23.06.2017) and 2026 Amendments.
class LegalConstants {
  // Banned misleading quantity words per Rule 9(6)
  static const List<String> bannedQuantityWords = [
    'minimum',
    'not less than',
    'average',
    'about',
    'approximately',
    'approx',
    'approx.',
  ];

  // Permitted languages per Rule 9(4): Hindi in Devanagari script OR English
  static const List<String> primaryPermittedLanguages = [
    'Hindi (Devanagari)',
    'English',
  ];

  // 16 Legal Sections of the Full Metrology Audit
  static const List<String> legalAuditSections = [
    'Section 1: Product Identity & Metadata',
    'Section 2: Reference Calibration (₹10 Standard)',
    'Section 3: Rule 6 Mandatory Declarations',
    'Section 4: Rule 7 Size & Height Verification',
    'Section 5: Principal Display Panel (PDP) Analysis',
    'Section 6: Rule 8 Declaration Placement & Free Space',
    'Section 7: Rule 9 Manner, Contrast & Legibility',
    'Section 8: Rule 11 Net Quantity Verification',
    'Section 9: First Schedule Maximum Permissible Error (MPE)',
    'Section 10: Fifth Schedule Statutory Lot Sampling',
    'Section 11: Rule 18 Price vs MRP Discipline',
    'Section 12: Rule 6(11) Unit Sale Price (USP) & Exemptions',
    'Section 13: Conditional Checks (Origin, Veg/Non-Veg, GM)',
    'Section 14: Repeat Offender & Recidivism Intelligence',
    'Section 15: Section 36 Indicative Compounding Estimator',
    'Section 16: Cryptographic Evidence Pack & Hash Chain',
  ];
}
