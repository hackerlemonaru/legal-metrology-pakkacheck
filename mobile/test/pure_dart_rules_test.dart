import '../lib/core/law/rules_engine.dart';
import '../lib/core/law/law_config_service.dart';
import '../lib/models/audit_record.dart';
import '../lib/services/repeat_offender_service.dart';

void assertTrue(bool condition, String message) {
  if (!condition) {
    throw Exception('FAILED: $message');
  }
}

void assertEqual<T>(T actual, T expected, String message) {
  if (actual != expected) {
    throw Exception('FAILED: $message (Expected: $expected, Got: $actual)');
  }
}

void main() {
  print('================================================================');
  print('RUNNING LEGAL METROLOGY FUNCTIONALITY ACCEPTANCE TEST SUITE');
  print('================================================================');

  int passed = 0;

  // 1. Rule 7 Table-I 5-row tests
  assertEqual(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 45.0), 1.0, 'Rule 7 <=50cm2 normal');
  assertEqual(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 45.0, isMouldedOrFormed: true), 1.5, 'Rule 7 <=50cm2 moulded');
  assertEqual(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 80.0), 1.5, 'Rule 7 50-100cm2 normal');
  assertEqual(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 80.0, isMouldedOrFormed: true), 3.0, 'Rule 7 50-100cm2 moulded');
  assertEqual(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 180.0), 2.5, 'Rule 7 100-500cm2 normal (Tata Salt)');
  assertEqual(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 180.0, isMouldedOrFormed: true), 4.0, 'Rule 7 100-500cm2 moulded');
  assertEqual(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 1200.0), 4.0, 'Rule 7 500-2500cm2 normal');
  assertEqual(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 1200.0, isMouldedOrFormed: true), 6.0, 'Rule 7 500-2500cm2 moulded');
  assertEqual(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 3000.0), 6.0, 'Rule 7 >2500cm2 normal');
  assertEqual(LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: 3000.0, isMouldedOrFormed: true), 6.0, 'Rule 7 >2500cm2 moulded');
  print('✓ Rule 7 Table-I (5 rows) tests PASSED (10/10)');
  passed += 10;

  // 2. First Schedule Table-I MPE 9-row tests + Para 1(2) Rounding
  assertEqual(LegalRulesEngine.computeMpeGrams(50.0), 4.5, 'MPE 50g');
  assertEqual(LegalRulesEngine.computeMpeGrams(80.0), 4.5, 'MPE 80g');
  assertEqual(LegalRulesEngine.computeMpeGrams(140.0), 6.3, 'MPE 140g (4.5% rounded to 1 decimal)');
  assertEqual(LegalRulesEngine.computeMpeGrams(250.0), 9.0, 'MPE 250g (fixed)');
  assertEqual(LegalRulesEngine.computeMpeGrams(400.0), 12.0, 'MPE 400g (3%)');
  assertEqual(LegalRulesEngine.computeMpeGrams(1000.0), 15.0, 'MPE 1000g / 1kg (fixed)');
  assertEqual(LegalRulesEngine.computeMpeGrams(5000.0), 75.0, 'MPE 5000g (1.5% next whole g)');
  assertEqual(LegalRulesEngine.computeMpeGrams(12000.0), 150.0, 'MPE 12000g (fixed)');
  assertEqual(LegalRulesEngine.computeMpeGrams(20000.0), 200.0, 'MPE 20000g (1%)');
  print('✓ First Schedule Table-I (9 rows + rounding) tests PASSED (9/9)');
  passed += 9;

  // 3. Single-pack quantity evaluation test
  final singlePackPass = LegalRulesEngine.evaluateSinglePackQuantity(declaredGrams: 1000.0, observedGrams: 998.4);
  assertTrue(singlePackPass['is_pass'] == true, 'Single pack pass');
  assertEqual(singlePackPass['mpe_grams'], 15.0, 'Single pack MPE');

  final singlePackFail = LegalRulesEngine.evaluateSinglePackQuantity(declaredGrams: 1000.0, observedGrams: 980.0);
  assertTrue(singlePackFail['is_pass'] == false, 'Single pack fail');
  assertEqual(singlePackFail['status'], 'FAIL', 'Single pack status FAIL');
  print('✓ Single Pack Indicative Quantity tests PASSED (4/4)');
  passed += 4;

  // 4. Rule 9(6) Misleading Quantity words test
  final b1 = LegalRulesEngine.checkMisleadingQuantityWording('Net Wt. approx. 140 g');
  assertTrue(b1['is_violation'] == true, 'Detects approx');
  final b2 = LegalRulesEngine.checkMisleadingQuantityWording('Minimum Net Qty 1 kg');
  assertTrue(b2['is_violation'] == true, 'Detects minimum');
  final b3 = LegalRulesEngine.checkMisleadingQuantityWording('Net Quantity: 1 kg');
  assertTrue(b3['is_violation'] == false, 'Passes clean quantity');
  print('✓ Rule 9(6) Misleading Words tests PASSED (3/3)');
  passed += 3;

  // 5. Rule 18(2) Price Discipline tests (E-Commerce Killer Check)
  final p1 = LegalRulesEngine.checkPriceDiscipline(mrpInr: 28.00, sellingPriceInr: 32.00);
  assertTrue(p1['is_violation'] == true, 'Flags price > MRP');
  assertEqual(p1['excess_inr'], 4.00, 'Calculates excess INR');
  final p2 = LegalRulesEngine.checkPriceDiscipline(mrpInr: 28.00, sellingPriceInr: 28.00);
  assertTrue(p2['is_violation'] == false, 'Passes price == MRP');
  print('✓ Rule 18(2) Price Discipline tests PASSED (3/3)');
  passed += 3;

  // 6. Rule 6(11) USP Exemption gate tests
  assertTrue(!LegalRulesEngine.isUspMandatory(pdpAreaCm2: 180.0, mrpInr: 28.00, isNetQtyUnitSingle: true, isWholesalePackage: false, isCombinationPack: false), 'Exempts Net Qty = 1kg');
  assertTrue(!LegalRulesEngine.isUspMandatory(pdpAreaCm2: 80.0, mrpInr: 50.00, isNetQtyUnitSingle: false, isWholesalePackage: false, isCombinationPack: false), 'Exempts PDP <= 100cm2');
  assertTrue(LegalRulesEngine.isUspMandatory(pdpAreaCm2: 250.0, mrpInr: 120.00, isNetQtyUnitSingle: false, isWholesalePackage: false, isCombinationPack: false), 'Requires standard multi-unit');
  print('✓ Rule 6(11) USP Exemption Gate tests PASSED (3/3)');
  passed += 3;

  // 7. Section 36 Compounding Estimator tests
  assertTrue(LegalRulesEngine.estimateCompoundingBand(violationCount: 0, hasQuantityViolation: false, repeatOffenceCount: 0).contains('₹0'), 'Zero violations estimate');
  assertTrue(LegalRulesEngine.estimateCompoundingBand(violationCount: 1, hasQuantityViolation: false, repeatOffenceCount: 0).contains('₹5,000 – ₹25,000'), 'First declaration violation estimate');
  assertTrue(LegalRulesEngine.estimateCompoundingBand(violationCount: 1, hasQuantityViolation: true, repeatOffenceCount: 0).contains('₹10,000 – ₹25,000'), 'Quantity violation min 10k estimate');
  print('✓ Section 36 Indicative Compounding tests PASSED (3/3)');
  passed += 3;

  // 8. LawConfigService Versioning & Metadata Export
  final lawConfig = LawConfigService();
  assertEqual(lawConfig.currentVersion, '2026-09-07-v7', 'Current law config version');
  assertEqual(lawConfig.borderlineThresholdMm, 0.30, 'Borderline threshold mm');
  final meta = lawConfig.exportConfigMetadata();
  assertEqual(meta['rule7_table1_rows'], 5, 'Rule 7 has 5 rows in config');
  assertEqual(meta['first_schedule_table1_rows'], 9, 'First schedule has 9 rows in config');
  print('✓ LawConfigService Versioning & Metadata Tests PASSED (4/4)');
  passed += 4;

  // 9. Repeat Offender Intelligence Aggregation Tests
  final testAudits = [
    AuditRecord(
      id: 'aud-1',
      auditNumber: 'AUD-001',
      inspectorId: 'insp-1',
      createdFrom: AuditOrigin.assignedTask,
      status: AuditStatus.locked,
      overallVerdict: AuditVerdict.compliant,
      gtin: '8901030022180',
      productName: 'TATA SALT',
      genericName: 'Iodised Salt',
      pdpAreaCm2: 180.0,
      pdpSource: 'Registry',
      coinMajorAxisPx: 182.0,
      coinScaleMmPerPx: 0.148,
      coinRingRatio: 0.66,
      coinConfidence: 0.97,
      declaredQuantityStr: '1 kg',
      observedQuantityStr: '998.4 g',
      mpeStr: '15.0 g',
      quantityDeviationStr: '-1.6 g',
      quantityVerdict: 'PASS',
      passedChecksCount: 15,
      failedChecksCount: 0,
      warningChecksCount: 0,
      reviewChecksCount: 0,
      undetectedChecksCount: 0,
      notApplicableChecksCount: 0,
      notMeasuredChecksCount: 0,
      indicativeCompoundingBand: '₹0',
      deviceInfo: 'Android 15',
      modelVersion: 'MODEL_UNAVAILABLE',
      ruleConfigVersion: '2026-09-07-v7',
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    AuditRecord(
      id: 'aud-2',
      auditNumber: 'AUD-002',
      inspectorId: 'insp-1',
      createdFrom: AuditOrigin.unscheduledCheck,
      status: AuditStatus.locked,
      overallVerdict: AuditVerdict.nonCompliant,
      gtin: '8901030022180',
      productName: 'TATA SALT',
      genericName: 'Iodised Salt',
      pdpAreaCm2: 180.0,
      pdpSource: 'Registry',
      coinMajorAxisPx: 182.0,
      coinScaleMmPerPx: 0.148,
      coinRingRatio: 0.66,
      coinConfidence: 0.97,
      declaredQuantityStr: '1 kg',
      observedQuantityStr: '970.0 g',
      mpeStr: '15.0 g',
      quantityDeviationStr: '-30.0 g',
      quantityVerdict: 'FAIL',
      passedChecksCount: 14,
      failedChecksCount: 1,
      warningChecksCount: 0,
      reviewChecksCount: 0,
      undetectedChecksCount: 0,
      notApplicableChecksCount: 0,
      notMeasuredChecksCount: 0,
      indicativeCompoundingBand: '₹10,000 – ₹25,000',
      deviceInfo: 'Android 15',
      modelVersion: 'MODEL_UNAVAILABLE',
      ruleConfigVersion: '2026-09-07-v7',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  final dossier = RepeatOffenderService().buildEntityDossier(
    entityName: 'TATA SALT',
    historicalAudits: testAudits,
  );

  assertEqual(dossier.totalAudits, 2, 'Total audits aggregated');
  assertEqual(dossier.violationCount, 1, 'Violation count aggregated');
  assertEqual(dossier.cleanCount, 1, 'Clean count aggregated');
  assertEqual(dossier.riskLevel, RecidivismRiskLevel.watchlist, 'Risk level is WATCHLIST');
  print('✓ RepeatOffenderService Aggregation Tests PASSED (4/4)');
  passed += 4;

  print('================================================================');
  print('ALL $passed TESTS EXECUTED AND PASSED WITH ZERO ERRORS');
  print('================================================================');
}
