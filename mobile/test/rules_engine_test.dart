import 'package:flutter_test/flutter_test.dart';
import 'package:legal_metrology_auditor/core/law/rules_engine.dart';

void main() {
  group('Rule 7 Table-I Numeral & Letter Height Tests (Post-GSR 629(E))', () {
    test('PDP <= 50 cm2 requires 1.0 mm normal / 1.5 mm moulded', () {
      expect(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 45.0), 1.0);
      expect(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 45.0, isMouldedOrFormed: true), 1.5);
    });

    test('50 < PDP <= 100 cm2 requires 1.5 mm normal / 3.0 mm moulded', () {
      expect(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 80.0), 1.5);
      expect(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 80.0, isMouldedOrFormed: true), 3.0);
    });

    test('100 < PDP <= 500 cm2 requires 2.5 mm normal / 4.0 mm moulded (Tata Salt 180cm2 case)', () {
      expect(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 180.0), 2.5);
      expect(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 180.0, isMouldedOrFormed: true), 4.0);
    });

    test('500 < PDP <= 2500 cm2 requires 4.0 mm normal / 6.0 mm moulded', () {
      expect(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 1200.0), 4.0);
      expect(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 1200.0, isMouldedOrFormed: true), 6.0);
    });

    test('PDP > 2500 cm2 requires 6.0 mm normal / 6.0 mm moulded', () {
      expect(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 3000.0), 6.0);
      expect(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 3000.0, isMouldedOrFormed: true), 6.0);
    });
  });

  group('First Schedule Table-I MPE & Rounding Tests (Exact 9 Rows)', () {
    test('50g package (9.0%) -> 4.5 g MPE', () {
      expect(LegalRulesEngine.computeMpeGrams(50.0), 4.5);
    });

    test('80g package (Fixed row) -> 4.5 g fixed MPE', () {
      expect(LegalRulesEngine.computeMpeGrams(80.0), 4.5);
    });

    test('140g package (4.5%) -> 6.3 g MPE (rounded to 1 decimal)', () {
      expect(LegalRulesEngine.computeMpeGrams(140.0), 6.3);
    });

    test('250g package (Fixed row) -> 9.0 g fixed MPE', () {
      expect(LegalRulesEngine.computeMpeGrams(250.0), 9.0);
    });

    test('400g package (3.0%) -> 12.0 g MPE', () {
      expect(LegalRulesEngine.computeMpeGrams(400.0), 12.0);
    });

    test('1000g / 1kg package (Fixed row) -> 15.0 g fixed MPE', () {
      expect(LegalRulesEngine.computeMpeGrams(1000.0), 15.0);
    });

    test('5000g / 5kg package (1.5%) -> 75.0 g MPE (next whole g)', () {
      expect(LegalRulesEngine.computeMpeGrams(5000.0), 75.0);
    });

    test('12000g package (Fixed row) -> 150.0 g fixed MPE', () {
      expect(LegalRulesEngine.computeMpeGrams(12000.0), 150.0);
    });

    test('20000g package (1.0%) -> 200.0 g MPE', () {
      expect(LegalRulesEngine.computeMpeGrams(20000.0), 200.0);
    });
  });

  group('Rule 9(6) Misleading Quantity Words Tests', () {
    test('Detects banned word "approx"', () {
      final res = LegalRulesEngine.checkMisleadingQuantityWording('Net Wt. approx. 140 g');
      expect(res['is_violation'], true);
      expect(res['status'], 'FAIL');
      expect(res['matched_word'], 'approx');
    });

    test('Detects banned word "minimum"', () {
      final res = LegalRulesEngine.checkMisleadingQuantityWording('Minimum net quantity: 1 kg');
      expect(res['is_violation'], true);
      expect(res['status'], 'FAIL');
      expect(res['matched_word'], 'minimum');
    });

    test('Passes standard clean quantity statement', () {
      final res = LegalRulesEngine.checkMisleadingQuantityWording('Net Quantity: 1 kg (1000 g)');
      expect(res['is_violation'], false);
      expect(res['status'], 'PASS');
    });
  });

  group('Rule 18(2) Price Discipline Tests', () {
    test('Flags selling price exceeding declared MRP', () {
      final res = LegalRulesEngine.checkPriceDiscipline(mrpInr: 28.00, sellingPriceInr: 32.00);
      expect(res['is_violation'], true);
      expect(res['status'], 'FAIL');
      expect(res['excess_inr'], 4.00);
    });

    test('Passes selling price equal to or below declared MRP', () {
      final res = LegalRulesEngine.checkPriceDiscipline(mrpInr: 28.00, sellingPriceInr: 28.00);
      expect(res['is_violation'], false);
      expect(res['status'], 'PASS');
    });
  });

  group('Rule 6(11) USP Exemption Gate Tests', () {
    test('Exempts package where Net Qty = 1 kg (MRP = USP)', () {
      final isRequired = LegalRulesEngine.isUspMandatory(
        pdpAreaCm2: 180.0,
        mrpInr: 28.00,
        isNetQtyUnitSingle: true,
        isWholesalePackage: false,
        isCombinationPack: false,
      );
      expect(isRequired, false);
    });

    test('Exempts package where PDP <= 100 cm2 or MRP <= Rs 35', () {
      final isRequired = LegalRulesEngine.isUspMandatory(
        pdpAreaCm2: 80.0,
        mrpInr: 50.00,
        isNetQtyUnitSingle: false,
        isWholesalePackage: false,
        isCombinationPack: false,
      );
      expect(isRequired, false);
    });

    test('Requires USP for standard multi-unit non-exempt package', () {
      final isRequired = LegalRulesEngine.isUspMandatory(
        pdpAreaCm2: 250.0,
        mrpInr: 120.00,
        isNetQtyUnitSingle: false,
        isWholesalePackage: false,
        isCombinationPack: false,
      );
      expect(isRequired, true);
    });
  });

  group('Section 36 Indicative Compounding Estimator Tests', () {
    test('Zero violations returns Rs 0', () {
      final estimate = LegalRulesEngine.estimateCompoundingBand(
        violationCount: 0,
        hasQuantityViolation: false,
        repeatOffenceCount: 0,
      );
      expect(estimate, contains('₹0'));
    });

    test('First declaration violation returns First Offence band', () {
      final estimate = LegalRulesEngine.estimateCompoundingBand(
        violationCount: 1,
        hasQuantityViolation: false,
        repeatOffenceCount: 0,
      );
      expect(estimate, contains('₹5,000 – ₹25,000'));
    });

    test('Quantity shortfall triggers Section 36(2) minimum Rs 10k', () {
      final estimate = LegalRulesEngine.estimateCompoundingBand(
        violationCount: 1,
        hasQuantityViolation: true,
        repeatOffenceCount: 0,
      );
      expect(estimate, contains('₹10,000 – ₹25,000'));
    });
  });
}
