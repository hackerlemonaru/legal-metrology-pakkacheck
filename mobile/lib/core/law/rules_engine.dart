import '../constants/legal_constants.dart';

/// Rule 7 Table-I Row Definition
class Rule7Row {
  final double minArea;
  final double? maxArea; // null for unbounded (> 2500 cm²)
  final double normalMinHeightMm;
  final double mouldedMinHeightMm;

  const Rule7Row({
    required this.minArea,
    this.maxArea,
    required this.normalMinHeightMm,
    required this.mouldedMinHeightMm,
  });
}

/// First Schedule Table-I MPE Row Definition
enum MpeType { percentage, fixedGrams }

class FirstScheduleMpeRow {
  final double minQtyGrams;
  final double? maxQtyGrams; // null for > 15000g
  final MpeType type;
  final double value;

  const FirstScheduleMpeRow({
    required this.minQtyGrams,
    this.maxQtyGrams,
    required this.type,
    required this.value,
  });
}

/// Authoritative Legal Metrology Rules Engine (v7.0 Audited)
class LegalRulesEngine {
  /// Rule 7 Table-I: Minimum height of numerals and letters (by weight or volume)
  /// Post-GSR 629(E) (23.06.2017) — EXACT 5 ROWS
  static const List<Rule7Row> rule7Table1 = [
    Rule7Row(minArea: 0, maxArea: 50, normalMinHeightMm: 1.0, mouldedMinHeightMm: 1.5),
    Rule7Row(minArea: 50, maxArea: 100, normalMinHeightMm: 1.5, mouldedMinHeightMm: 3.0),
    Rule7Row(minArea: 100, maxArea: 500, normalMinHeightMm: 2.5, mouldedMinHeightMm: 4.0),
    Rule7Row(minArea: 500, maxArea: 2500, normalMinHeightMm: 4.0, mouldedMinHeightMm: 6.0),
    Rule7Row(minArea: 2500, maxArea: null, normalMinHeightMm: 6.0, mouldedMinHeightMm: 6.0),
  ];

  /// Get required numeral/letter height in mm based on PDP area and packaging type
  static double getRequiredNumeralHeight({
    required double pdpAreaCm2,
    bool isMouldedOrFormed = false,
  }) {
    for (final row in rule7Table1) {
      if (pdpAreaCm2 > row.minArea && (row.maxArea == null || pdpAreaCm2 <= row.maxArea!)) {
        return isMouldedOrFormed ? row.mouldedMinHeightMm : row.normalMinHeightMm;
      }
    }
    return 2.50; // Fallback default
  }

  /// First Schedule Table-I: Maximum Permissible Error (MPE) on Net Quantity
  /// EXACT 9 ROWS
  static const List<FirstScheduleMpeRow> firstScheduleTable1 = [
    FirstScheduleMpeRow(minQtyGrams: 0, maxQtyGrams: 50, type: MpeType.percentage, value: 9.0),
    FirstScheduleMpeRow(minQtyGrams: 50, maxQtyGrams: 100, type: MpeType.fixedGrams, value: 4.5),
    FirstScheduleMpeRow(minQtyGrams: 100, maxQtyGrams: 200, type: MpeType.percentage, value: 4.5),
    FirstScheduleMpeRow(minQtyGrams: 200, maxQtyGrams: 300, type: MpeType.fixedGrams, value: 9.0),
    FirstScheduleMpeRow(minQtyGrams: 300, maxQtyGrams: 500, type: MpeType.percentage, value: 3.0),
    FirstScheduleMpeRow(minQtyGrams: 500, maxQtyGrams: 1000, type: MpeType.fixedGrams, value: 15.0),
    FirstScheduleMpeRow(minQtyGrams: 1000, maxQtyGrams: 10000, type: MpeType.percentage, value: 1.5),
    FirstScheduleMpeRow(minQtyGrams: 10000, maxQtyGrams: 15000, type: MpeType.fixedGrams, value: 150.0),
    FirstScheduleMpeRow(minQtyGrams: 15000, maxQtyGrams: null, type: MpeType.percentage, value: 1.0),
  ];

  /// Compute exact MPE in grams for a given declared net quantity in grams.
  /// Applies First Schedule Para 1(2) rounding rules:
  /// - Declared qty <= 1000g: rounded to nearest 0.1 g
  /// - Declared qty > 1000g: rounded up to next whole g
  static double computeMpeGrams(double declaredGrams) {
    for (final row in firstScheduleTable1) {
      if (declaredGrams > row.minQtyGrams && (row.maxQtyGrams == null || declaredGrams <= row.maxQtyGrams!)) {
        if (row.type == MpeType.fixedGrams) {
          return row.value;
        } else {
          final rawMpe = (declaredGrams * row.value) / 100.0;
          if (declaredGrams <= 1000.0) {
            return (rawMpe * 10).roundToDouble() / 10.0;
          } else {
            return rawMpe.ceilToDouble();
          }
        }
      }
    }
    return (declaredGrams * 0.015).ceilToDouble();
  }

  /// Check single pack quantity compliance (Indicative single-pack check)
  static Map<String, dynamic> evaluateSinglePackQuantity({
    required double declaredGrams,
    required double observedGrams,
  }) {
    final mpe = computeMpeGrams(declaredGrams);
    final deviation = observedGrams - declaredGrams;
    final isDeficientBeyondMpe = (declaredGrams - observedGrams) > mpe;

    return {
      'mpe_grams': mpe,
      'deviation_grams': deviation,
      'is_pass': !isDeficientBeyondMpe,
      'status': isDeficientBeyondMpe ? 'FAIL' : 'PASS',
      'legal_note': 'Indicative single-pack check. Statutory verdict requires Fifth Schedule lot sampling.',
    };
  }

  /// Rule 9(6) Check: Scan quantity line for banned misleading words
  static Map<String, dynamic> checkMisleadingQuantityWording(String quantityText) {
    final lower = quantityText.toLowerCase();
    for (final word in LegalConstants.bannedQuantityWords) {
      if (lower.contains(word)) {
        return {
          'is_violation': true,
          'status': 'FAIL',
          'matched_word': word,
          'why': 'Rule 12(6) prohibits misleading words like "$word" in quantity declarations.',
        };
      }
    }
    return {
      'is_violation': false,
      'status': 'PASS',
      'matched_word': null,
      'why': 'No misleading quantity words detected.',
    };
  }

  /// Rule 18(2) Price Discipline: Check if Selling / Listing Price exceeds MRP
  static Map<String, dynamic> checkPriceDiscipline({
    required double mrpInr,
    required double sellingPriceInr,
  }) {
    final isViolation = sellingPriceInr > mrpInr;
    return {
      'is_violation': isViolation,
      'status': isViolation ? 'FAIL' : 'PASS',
      'excess_inr': isViolation ? (sellingPriceInr - mrpInr) : 0.0,
      'why': isViolation
          ? 'Rule 18(2) violation: Selling price (₹$sellingPriceInr) exceeds declared MRP (₹$mrpInr).'
          : 'Compliant: Selling price (₹$sellingPriceInr) is within declared MRP (₹$mrpInr).',
    };
  }

  /// Rule 6(11) Unit Sale Price (USP) Exemption Gate
  static bool isUspMandatory({
    required double pdpAreaCm2,
    required double mrpInr,
    required bool isNetQtyUnitSingle, // true if net qty is exactly 1g, 1kg, 1l, 1m, 1 unit
    required bool isWholesalePackage,
    required bool isCombinationPack,
  }) {
    if (isWholesalePackage) return false;
    if (isNetQtyUnitSingle) return false; // 2nd proviso (MRP == USP)
    if (pdpAreaCm2 <= 100 || mrpInr <= 35) return false;
    if (isCombinationPack) return false;
    return true;
  }

  /// Indicative Compounding Estimator under Section 36 & Jan Vishwas 2026 Overlay
  static String estimateCompoundingBand({
    required int violationCount,
    required bool hasQuantityViolation,
    required int repeatOffenceCount,
  }) {
    if (violationCount == 0) return '₹0 (No Violations)';

    if (repeatOffenceCount == 0) {
      // First Offence
      if (hasQuantityViolation) {
        return '₹10,000 – ₹25,000 (Section 36(2) Minimum ₹10k)';
      } else {
        return '₹5,000 – ₹25,000 (Indicative Compounding / JV2026 Notice)';
      }
    } else if (repeatOffenceCount == 1) {
      // Second Offence
      return '₹25,000 – ₹50,000 (Section 36(1) Second Contravention)';
    } else {
      // Subsequent Offence
      return '₹50,000 – ₹1,00,000 (Repeat Offender Section 36 / Court Prosecution)';
    }
  }
}
