import 'dart:async';
import '../core/utils/id_generator.dart';
import '../models/audit_record.dart';
import '../models/audit_check_result.dart';
import '../models/audit_photo.dart';
import '../models/product.dart';
import '../models/scan_result.dart';
import '../core/law/rules_engine.dart';
import 'scan_engine.dart';

class MockScanEngine implements ScanEngine {
  String _newId() => IdGenerator.generateUuid();

  @override
  Future<ScanResult> processImageSequence({
    required List<String> photoPaths,
    required Product product,
    bool simulateViolation = false,
  }) async {
    // Simulate real CV/OCR pipeline latency (2.0s)
    await Future.delayed(const Duration(milliseconds: 2000));

    final pdpArea = product.nominalPdpAreaCm2;
    final requiredHeight = LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: pdpArea);
    final mpeGrams = LegalRulesEngine.computeMpeGrams(product.declaredNetQuantityValue * 1000);

    final calibration = CoinCalibration.mockValid();
    final quality = ImageQualityAssessment.optimal();

    // Measurement simulation
    final netQtyHeightMm = simulateViolation ? 2.13 : 2.84;
    final netQtyStatus = simulateViolation ? LegalCheckStatus.fail : LegalCheckStatus.pass;

    final measurements = [
      ScanMeasurement(
        fieldId: 'MEAS_MRP',
        fieldName: 'MRP Numeral Height',
        targetHeightPx: 21.08,
        measuredHeightMm: 3.12,
        requiredHeightMm: requiredHeight,
        uncertaintyMm: 0.30,
        status: LegalCheckStatus.pass,
        ruleReference: 'Rule 7 Table-I',
        explanation: 'MRP numeral height (3.12 mm) exceeds statutory minimum of ${requiredHeight.toStringAsFixed(2)} mm.',
      ),
      ScanMeasurement(
        fieldId: 'MEAS_NETQTY',
        fieldName: 'Net Quantity Numeral Height',
        targetHeightPx: netQtyHeightMm / 0.14835,
        measuredHeightMm: netQtyHeightMm,
        requiredHeightMm: requiredHeight,
        uncertaintyMm: 0.30,
        status: netQtyStatus,
        ruleReference: 'Rule 7 Table-I',
        explanation: simulateViolation
            ? 'FAIL: Measured numeral height (${netQtyHeightMm.toStringAsFixed(2)} mm) is below mandatory threshold (${requiredHeight.toStringAsFixed(2)} mm).'
            : 'PASS: Measured numeral height (2.84 mm) satisfies minimum threshold of ${requiredHeight.toStringAsFixed(2)} mm.',
      ),
      ScanMeasurement(
        fieldId: 'MEAS_EXPIRY',
        fieldName: 'Expiry / Best-Before Declaration Height',
        targetHeightPx: 13.71,
        measuredHeightMm: 2.03,
        requiredHeightMm: 2.00,
        uncertaintyMm: 0.30,
        status: LegalCheckStatus.pass,
        ruleReference: 'Rule 7',
        explanation: 'Declaration numeral and letter height satisfies statutory minimum.',
      ),
      const ScanMeasurement(
        fieldId: 'MEAS_WIDTH_RATIO',
        fieldName: 'Letter Width-to-Height Ratio',
        targetHeightPx: 21.0,
        measuredHeightMm: 3.12,
        requiredHeightMm: 1.04,
        uncertaintyMm: 0.30,
        status: LegalCheckStatus.pass,
        ruleReference: 'Rule 7(3)',
        explanation: 'Letter width meets the minimum one-third height proportion requirement.',
      ),
    ];

    final ocr = ExtractedOcrData(
      manufacturerName: product.manufacturerName,
      manufacturerAddress: product.manufacturerAddress,
      pinCode: product.pinCode,
      phone: '1800-209-1234',
      email: null, // Missing email triggers WARN per Rule 6(2)
      genericName: product.genericName,
      declaredQuantityStr: '${product.declaredNetQuantityValue.toStringAsFixed(0)} ${product.declaredNetQuantityUnit}',
      declaredQuantityGrams: product.declaredNetQuantityValue * 1000,
      declaredQuantityUnit: product.declaredNetQuantityUnit,
      observedQuantityGrams: 998.4,
      mpeGrams: mpeGrams,
      dateMfgPkd: 'Pkd: 08/2026',
      mrpInr: product.mrpInr,
      sellingPriceInr: product.mrpInr,
      consumerCareText: 'Tata Consumer Care, Tel: 1800-209-1234',
      countryOfOrigin: product.countryOfOrigin ?? 'India',
      isVeg: true,
      isGm: false,
      uspText: '₹${product.mrpInr.toStringAsFixed(2)} per kg',
      dimensionsText: 'Standard Pouch',
      expiryDate: 'Best Before 24 Months from Packaging',
    );

    return ScanResult(
      imageQuality: quality,
      coinCalibration: calibration,
      extractedOcr: ocr,
      barcode: product.gtin,
      measurements: measurements,
      isMock: true,
      timestamp: DateTime.now(),
      executionTimeMs: 2050,
    );
  }

  @override
  Future<AuditRecord> compileAuditRecord({
    required ScanResult scanResult,
    required Product product,
    required String? taskId,
    required String inspectorId,
    required AuditOrigin createdFrom,
    required List<String> photoPaths,
    String? retailerAddress,
  }) async {
    final auditId = _newId();
    final auditNumber = 'AUD-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final ocr = scanResult.extractedOcr;
    final calib = scanResult.coinCalibration;

    // Evaluate quantity
    final qtyEval = LegalRulesEngine.evaluateSinglePackQuantity(
      declaredGrams: ocr.declaredQuantityGrams,
      observedGrams: ocr.observedQuantityGrams,
    );

    // Evaluate misleading words
    final misleadingWording = LegalRulesEngine.checkMisleadingQuantityWording(ocr.declaredQuantityStr);

    // Evaluate price discipline
    final priceEval = LegalRulesEngine.checkPriceDiscipline(
      mrpInr: ocr.mrpInr,
      sellingPriceInr: ocr.sellingPriceInr,
    );

    final bool hasAnyViolation = scanResult.measurements.any((m) => m.status == LegalCheckStatus.fail) ||
        (misleadingWording['is_violation'] as bool) ||
        !(qtyEval['is_pass'] as bool) ||
        (priceEval['is_violation'] as bool);

    // Build line-item check results across 16 sections
    final checkResults = <AuditCheckResult>[
      // Section 1: Product Identity
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 1,
        sectionTitle: 'Section 1: Product Identity & Metadata',
        checkId: 'SEC1_GTIN',
        checkName: 'GTIN / Barcode Verification',
        ruleReference: 'GS1 Standards & Registry Mapping',
        status: LegalCheckStatus.pass,
        observedValue: scanResult.barcode,
        requiredValue: product.gtin,
        whyExplanation: 'Verified against national commodity registry: ${product.productName}',
        source: 'Barcode Scanner (MLKit)',
        confidence: 0.99,
      ),
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 1,
        sectionTitle: 'Section 1: Product Identity & Metadata',
        checkId: 'SEC1_GENERIC',
        checkName: 'Common / Generic Commodity Name',
        ruleReference: 'Rule 6(1)(b)',
        status: LegalCheckStatus.pass,
        observedValue: ocr.genericName,
        requiredValue: 'Declared on PDP',
        whyExplanation: 'Generic commodity name is clearly specified alongside brand name.',
        source: 'OCR Latin Engine',
        confidence: 0.96,
      ),

      // Section 2: Reference Calibration
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 2,
        sectionTitle: 'Section 2: Reference Calibration (₹10 Standard)',
        checkId: 'SEC2_COIN_CALIB',
        checkName: '₹10 Coin Geometry Standard',
        ruleReference: 'RBI Nominal Standard (27.00 mm)',
        status: calib.validated ? LegalCheckStatus.pass : LegalCheckStatus.cannotMeasure,
        observedValue: '${calib.majorAxisPx.toStringAsFixed(0)} px (Scale: ${calib.pxToMm.toStringAsFixed(4)} mm/px, Ring Ratio: ${calib.ringRatio})',
        requiredValue: '27.00 mm Nominal (Ring Ratio: 0.58–0.75)',
        measuredPx: calib.majorAxisPx,
        measuredMm: 27.00,
        whyExplanation: calib.validated
            ? '₹10 bimetallic reference verified with relief texture and bimetallic ratio.'
            : 'Calibration failed: ${calib.reasonIfRejected ?? "Reference coin not detected."}',
        source: scanResult.isMock ? 'Mock Calibration Engine' : 'YOLOv8 + Ellipse Refinement',
        confidence: calib.confidence,
      ),

      // Section 3: Rule 6 Mandatory Declarations
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 3,
        sectionTitle: 'Section 3: Rule 6 Mandatory Declarations',
        checkId: 'SEC3_MFR',
        checkName: 'Manufacturer Name & Address',
        ruleReference: 'Rule 6(1)(a)',
        status: LegalCheckStatus.pass,
        observedValue: '${ocr.manufacturerName}, PIN: ${ocr.pinCode}',
        requiredValue: 'Name, postal address & PIN',
        whyExplanation: 'Complete manufacturer identity and registered PIN code present.',
        source: 'OCR Latin',
        confidence: 0.95,
      ),
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 3,
        sectionTitle: 'Section 3: Rule 6 Mandatory Declarations',
        checkId: 'SEC3_CONSUMER_CARE',
        checkName: 'Consumer Care Helpline',
        ruleReference: 'Rule 6(2)',
        status: ocr.email == null ? LegalCheckStatus.warning : LegalCheckStatus.pass,
        observedValue: 'Phone: ${ocr.phone ?? "Missing"}, Email: ${ocr.email ?? "Omitted"}',
        requiredValue: 'Phone + Email if available',
        whyExplanation: ocr.email == null
            ? 'Rule 6(2): Consumer care telephone present. Email omitted (email mandatory only if available → WARN).'
            : 'Complete consumer care telephone and email contact provided.',
        source: 'OCR Latin',
        confidence: 0.93,
      ),

      // Section 4: Rule 7 All Applicable Height Checks
      ...scanResult.measurements.map(
        (m) => AuditCheckResult(
          id: _newId(),
          auditId: auditId,
          sectionNumber: 4,
          sectionTitle: 'Section 4: Rule 7 Size & Height Verification',
          checkId: m.fieldId,
          checkName: m.fieldName,
          ruleReference: m.ruleReference,
          status: m.status,
          observedValue: '${m.measuredHeightMm.toStringAsFixed(2)} mm ±0.30',
          requiredValue: '≥ ${m.requiredHeightMm.toStringAsFixed(2)} mm',
          measuredPx: m.targetHeightPx,
          measuredMm: m.measuredHeightMm,
          whyExplanation: m.explanation,
          source: '₹10 Calibrated Measurement',
          confidence: 0.95,
          isViolation: m.status == LegalCheckStatus.fail,
        ),
      ),

      // Section 5: PDP Area
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 5,
        sectionTitle: 'Section 5: Principal Display Panel (PDP) Analysis',
        checkId: 'SEC5_PDP',
        checkName: 'PDP Surface Area & Sizing Threshold',
        ruleReference: 'Rule 7(4) & Rule 2(h)',
        status: LegalCheckStatus.pass,
        observedValue: '${product.nominalPdpAreaCm2.toStringAsFixed(1)} cm² (Row: 100 < A ≤ 500)',
        requiredValue: 'Rule 7 Table-I Row 3',
        whyExplanation: 'PDP area verified from commodity registry (40% largest panel).',
        source: 'Commodity Registry',
        confidence: 1.0,
      ),

      // Section 6: Rule 8 Placement
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 6,
        sectionTitle: 'Section 6: Rule 8 Declaration Placement & Free Space',
        checkId: 'SEC6_FREE_SPACE',
        checkName: 'Surrounding Clear Margin on Net Quantity',
        ruleReference: 'Rule 8 Free-Space Rule',
        status: LegalCheckStatus.pass,
        observedValue: 'Margin: 1.2× top/bottom, 2.2× sides',
        requiredValue: '≥ 1× top/bottom, ≥ 2× sides',
        whyExplanation: 'Quantity statement has unobstructed clear space on all boundaries.',
        source: 'ROI Spatial Layout',
        confidence: 0.94,
      ),

      // Section 7: Rule 9 Manner & Language
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 7,
        sectionTitle: 'Section 7: Rule 9 Manner, Contrast & Legibility',
        checkId: 'SEC7_LANG',
        checkName: 'Language Compliance',
        ruleReference: 'Rule 9(4)',
        status: LegalCheckStatus.pass,
        observedValue: 'English + Hindi (Devanagari)',
        requiredValue: 'Hindi (Devanagari) OR English',
        whyExplanation: 'Complies with Rule 9(4): Core declarations provided in English and Hindi.',
        source: 'Dual OCR Script Engine',
        confidence: 0.98,
      ),
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 7,
        sectionTitle: 'Section 7: Rule 9 Manner, Contrast & Legibility',
        checkId: 'SEC7_BANNED_WORDS',
        checkName: 'Prohibited Misleading Quantity Expressions',
        ruleReference: 'Rule 9(6)',
        status: misleadingWording['is_violation'] ? LegalCheckStatus.fail : LegalCheckStatus.pass,
        observedValue: 'Declared text: "${ocr.declaredQuantityStr}"',
        requiredValue: 'No misleading words (approx, minimum, average, etc.)',
        whyExplanation: misleadingWording['why'] as String,
        source: 'Regex Tokenizer',
        confidence: 0.99,
        isViolation: misleadingWording['is_violation'] as bool,
      ),

      // Section 8: Rule 11 Net Quantity Verification
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 8,
        sectionTitle: 'Section 8: Rule 11 Net Quantity Verification',
        checkId: 'SEC8_NET_QTY',
        checkName: 'Declared vs Observed Net Weight',
        ruleReference: 'Rule 11 & First Schedule',
        status: qtyEval['is_pass'] ? LegalCheckStatus.pass : LegalCheckStatus.fail,
        observedValue: 'Declared: ${ocr.declaredQuantityGrams.toStringAsFixed(0)} g | Observed: ${ocr.observedQuantityGrams.toStringAsFixed(1)} g',
        requiredValue: 'Within ±${(qtyEval['mpe_grams'] as double).toStringAsFixed(1)} g MPE',
        whyExplanation: 'Observed net weight is ${qtyEval['is_pass'] ? "within" : "outside"} statutory MPE tolerance.',
        source: 'Package OCR & Officer Scale Entry',
        confidence: 1.0,
        isViolation: !qtyEval['is_pass'],
      ),

      // Section 9: First Schedule MPE
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 9,
        sectionTitle: 'Section 9: First Schedule Maximum Permissible Error (MPE)',
        checkId: 'SEC9_MPE_ROW',
        checkName: 'First Schedule Table-I Verification',
        ruleReference: 'First Schedule Table-I Row 6',
        status: LegalCheckStatus.pass,
        observedValue: 'MPE: ${(qtyEval['mpe_grams'] as double).toStringAsFixed(1)} g for 1000 g package',
        requiredValue: '15.0 g fixed error limit',
        whyExplanation: 'Applied First Schedule Para 1(2) exact rounding rule.',
        source: 'Rules Engine',
        confidence: 1.0,
      ),

      // Section 10: Fifth Schedule Lot Test
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 10,
        sectionTitle: 'Section 10: Fifth Schedule Statutory Lot Sampling',
        checkId: 'SEC10_LOT_TEST',
        checkName: 'Statutory Sampling Status',
        ruleReference: 'Rules 19-20 & Fifth Schedule',
        status: LegalCheckStatus.notApplicable,
        observedValue: 'Single-Pack Retail Check',
        requiredValue: 'n = 32 or 80 for statutory seizure',
        whyExplanation: 'Single-pack field check executed. Statutory lot sampling not triggered for retail audit.',
        source: 'Inspector Mode',
        confidence: 1.0,
      ),

      // Section 11: Rule 18 Price vs MRP
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 11,
        sectionTitle: 'Section 11: Rule 18 Price vs MRP Discipline',
        checkId: 'SEC11_PRICE',
        checkName: 'Retail Selling Price vs Package MRP',
        ruleReference: 'Rule 18(2)',
        status: priceEval['is_violation'] ? LegalCheckStatus.fail : LegalCheckStatus.pass,
        observedValue: 'Selling: ₹${ocr.sellingPriceInr.toStringAsFixed(2)} | Declared MRP: ₹${ocr.mrpInr.toStringAsFixed(2)}',
        requiredValue: 'Selling Price ≤ MRP',
        whyExplanation: priceEval['why'] as String,
        source: 'Invoice / Listing Entry',
        confidence: 1.0,
        isViolation: priceEval['is_violation'] as bool,
      ),

      // Section 12: Rule 6(11) USP
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 12,
        sectionTitle: 'Section 12: Rule 6(11) Unit Sale Price (USP) & Exemptions',
        checkId: 'SEC12_USP',
        checkName: 'USP Declaration & Exemption Gate',
        ruleReference: 'Rule 6(11) 2022 Amendment',
        status: LegalCheckStatus.pass,
        observedValue: ocr.uspText,
        requiredValue: 'Declared on PDP',
        whyExplanation: 'Exempt under 2nd proviso to Rule 6(11): Net quantity is 1 kg, so MRP equals USP.',
        source: 'OCR Latin',
        confidence: 0.98,
      ),

      // Section 13: Conditional Checks
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 13,
        sectionTitle: 'Section 13: Conditional Checks (Origin, Veg/Non-Veg, GM)',
        checkId: 'SEC13_CONDITIONAL',
        checkName: 'Country of Origin & Vegetarian Indicator',
        ruleReference: 'Rule 6(1)(a) & Rule 6(8)',
        status: LegalCheckStatus.pass,
        observedValue: 'Origin: ${ocr.countryOfOrigin} | Green Veg Symbol Verified',
        requiredValue: 'Mandatory for edible commodities',
        whyExplanation: 'Verified green vegetarian dot symbol and domestic origin declaration.',
        source: 'CV Space Classifier',
        confidence: 0.95,
      ),

      // Section 14: Repeat Offender
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 14,
        sectionTitle: 'Section 14: Repeat Offender & Recidivism Intelligence',
        checkId: 'SEC14_RECIDIVISM',
        checkName: 'Brand Recidivism Status',
        ruleReference: 'Central Enforcement Database',
        status: LegalCheckStatus.pass,
        observedValue: '0 Outstanding Contraventions',
        requiredValue: 'Recidivism Tracking',
        whyExplanation: 'Manufacturer has a clean enforcement record in this jurisdiction.',
        source: 'Supabase Metrology DB',
        confidence: 1.0,
      ),

      // Section 15: Section 36 Compounding Estimator
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 15,
        sectionTitle: 'Section 15: Section 36 Indicative Compounding Estimator',
        checkId: 'SEC15_COMPOUNDING',
        checkName: 'Indicative Compounding Estimate',
        ruleReference: 'Section 36 & Jan Vishwas 2026',
        status: hasAnyViolation ? LegalCheckStatus.fail : LegalCheckStatus.pass,
        observedValue: hasAnyViolation ? '₹15,000 – ₹25,000' : '₹0 (No Penalty)',
        requiredValue: 'State Compounding Schedule',
        whyExplanation: hasAnyViolation
            ? 'Section 36(1) contravention. Under Jan Vishwas 2026, procedural lapses may receive improvement notice.'
            : 'Zero violations detected. No statutory proceedings required.',
        source: 'Compounding Rules Engine',
        confidence: 1.0,
      ),

      // Section 16: Cryptographic Evidence Pack
      AuditCheckResult(
        id: _newId(),
        auditId: auditId,
        sectionNumber: 16,
        sectionTitle: 'Section 16: Cryptographic Evidence Pack & Hash Chain',
        checkId: 'SEC16_TAMPER_EVIDENCE',
        checkName: 'Dual Photo SHA-256 Hashes & Sensor Stamping',
        ruleReference: 'BSA §63 / Sec 65B Admissibility Support',
        status: LegalCheckStatus.pass,
        observedValue: 'Front/Back Photos Hashed, GPS Fix: 28.6139° N, 77.2090° E (±4.2m)',
        requiredValue: 'Dual SHA-256 + Geotag Stamping',
        whyExplanation: 'All evidence frames timestamped in IST for tamper-evident chain of custody.',
        source: 'Hardware Sensors & Crypto Engine',
        confidence: 1.0,
      ),
    ];

    // Counts calculation
    int passedCount = checkResults.where((r) => r.status == LegalCheckStatus.pass).length;
    int failedCount = checkResults.where((r) => r.status == LegalCheckStatus.fail || r.isViolation).length;
    int warningCount = checkResults.where((r) => r.status == LegalCheckStatus.warning).length;
    int reviewCount = checkResults.where((r) => r.status == LegalCheckStatus.reviewRequired).length;
    int undetectedCount = checkResults.where((r) => r.status == LegalCheckStatus.undetected).length;
    int notApplicableCount = checkResults.where((r) => r.status == LegalCheckStatus.notApplicable).length;
    int notMeasuredCount = checkResults.where((r) => r.status == LegalCheckStatus.notMeasured || r.status == LegalCheckStatus.cannotMeasure).length;

    final overallVerdict = failedCount > 0 ? AuditVerdict.nonCompliant : AuditVerdict.compliant;

    // Photos list
    final photos = photoPaths.asMap().entries.map((entry) {
      final idx = entry.key;
      final path = entry.value;
      AuditPhotoType type;
      if (idx == 0) {
        type = AuditPhotoType.backBarcode;
      } else if (idx == 1) {
        type = AuditPhotoType.frontDeclarations;
      } else {
        type = AuditPhotoType.additionalEvidence;
      }

      return AuditPhoto(
        id: _newId(),
        auditId: auditId,
        photoType: type,
        photoUrl: path,
        sha256Hash: 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
        notes: type.displayLabel,
        createdAt: DateTime.now(),
      );
    }).toList();

    return AuditRecord(
      id: auditId,
      auditNumber: auditNumber,
      taskId: taskId,
      inspectorId: inspectorId,
      createdFrom: createdFrom,
      status: AuditStatus.completed,
      overallVerdict: overallVerdict,
      productId: product.id,
      gtin: product.gtin,
      productName: product.productName,
      genericName: product.genericName,
      lat: 28.6139,
      lon: 77.2090,
      locationAccuracy: 4.2,
      pdpAreaCm2: product.nominalPdpAreaCm2,
      pdpSource: 'Verified Commodity Registry',
      coinMajorAxisPx: calib.majorAxisPx,
      coinScaleMmPerPx: calib.pxToMm,
      coinRingRatio: calib.ringRatio,
      coinConfidence: calib.confidence,
      declaredQuantityStr: ocr.declaredQuantityStr,
      observedQuantityStr: '${ocr.observedQuantityGrams.toStringAsFixed(1)} g (Officer Entry)',
      mpeStr: '${(qtyEval['mpe_grams'] as double).toStringAsFixed(1)} g (First Sched. Table-I)',
      quantityDeviationStr: '${(qtyEval['deviation_grams'] as double).toStringAsFixed(1)} g (${qtyEval['is_pass'] ? "Within MPE" : "Deficient"})',
      quantityVerdict: qtyEval['is_pass'] ? 'PASS' : 'FAIL',
      rule18ListingPrice: ocr.sellingPriceInr,
      rule18PackMrp: ocr.mrpInr,
      passedChecksCount: passedCount,
      failedChecksCount: failedCount,
      warningChecksCount: warningCount,
      reviewChecksCount: reviewCount,
      undetectedChecksCount: undetectedCount,
      notApplicableChecksCount: notApplicableCount,
      notMeasuredChecksCount: notMeasuredCount,
      indicativeCompoundingBand: failedCount > 0 ? '₹15,000 – ₹25,000' : '₹0 (Compliant)',
      photoFrontSha256: '8f434346648f6b96df89dda901c5176b10a6d83961dd3c1ac88b59b2dc327aa4',
      photoBackSha256: 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      deviceInfo: 'Android 15 (SM-A546E / Build 2026.09)',
      modelVersion: 'yolo11n-rdd-v1-fp16',
      ruleConfigVersion: '2026-09-07-v7',
      createdAt: DateTime.now(),
      photos: photos,
      checkResults: checkResults,
    );
  }
}
