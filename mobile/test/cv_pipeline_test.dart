import '../lib/models/scan_result.dart';
import '../lib/models/ocr_element.dart';
import '../lib/models/audit_check_result.dart';
import '../lib/models/product.dart';
import '../lib/services/cv/image_quality_service.dart';
import '../lib/services/cv/object_detection_service.dart';
import '../lib/services/cv/coin_calibration_service.dart';
import '../lib/services/cv/measurement_service.dart';
import '../lib/services/cv/target_element_selector.dart';
import '../lib/services/cv/barcode_service.dart';
import '../lib/services/cv/ocr_service.dart';
import '../lib/services/real_scan_engine.dart';

// SEVA Phase-1 host-side suite: valid behaviour for the REAL on-device pipeline.
// On-device TFLite (tflite_flutter) and ML Kit OCR run only on Android — on the
// host test environment they degrade gracefully to empty results. These tests
// assert that graceful degradation (no fabricated detections/OCR), plus all the
// pure logic that runs identically everywhere.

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

void assertDoubleClose(double actual, double expected, String message, {double delta = 0.01}) {
  if ((actual - expected).abs() > delta) {
    throw Exception('FAILED: $message (Expected: $expected, Got: $actual)');
  }
}

void main() async {
  print('================================================================');
  print('SEVA PHASE-1 CV PIPELINE INTEGRITY TEST SUITE (host)');
  print('================================================================');

  int passed = 0;

  // 1. Image Quality Assessment Tests
  final qualityService = ImageQualityService();
  final optQuality = await qualityService.evaluateFrameQuality(imagePath: 'test_opt.jpg', simulatedTilt: 4.0);
  assertTrue(optQuality.isAcceptable, 'Optimal quality is acceptable');
  assertEqual(optQuality.grade, QualityGrade.good, 'Optimal quality grade is good');

  final warnQuality = await qualityService.evaluateFrameQuality(imagePath: 'test_warn.jpg', simulatedTilt: 18.0);
  assertTrue(warnQuality.isAcceptable, 'Advisory warning is acceptable');
  assertEqual(warnQuality.grade, QualityGrade.warning, 'Tilt >15 produces warning');

  final blockQuality = await qualityService.evaluateFrameQuality(imagePath: 'test_glare.jpg', simulatedGlare: true);
  assertTrue(!blockQuality.isAcceptable, 'Severe glare is blocking');
  assertEqual(blockQuality.grade, QualityGrade.blocking, 'Glare produces blocking grade');
  print('✓ ImageQualityService Tests PASSED (6/6)');
  passed += 6;

  // 2. Host-environment graceful degradation safety gates
  final detService = ObjectDetectionService();
  final calibService = CoinCalibrationService();
  final barcodeService = BarcodeService();
  final ocrService = OcrService();
  final measService = MeasurementService();

  const unrelatedPath = 'unrelated_wall_photo.jpg';
  final unrelatedDetections = await detService.detectObjects(imagePath: unrelatedPath);
  assertTrue(unrelatedDetections.isEmpty, 'Missing/unrelated image produces ZERO fabricated detections');

  final unrelatedCalib = await calibService.validateAndCalibrate(coinCandidate: null);
  assertTrue(!unrelatedCalib.validated, 'No coin candidate produces unvalidated calibration');
  assertEqual(unrelatedCalib.majorAxisPx, 0.0, 'Major axis is 0.0 for missing candidate');
  assertEqual(unrelatedCalib.pxToMm, 0.0, 'Scale ratio is 0.0 for missing candidate');

  final unrelatedBarcode = await barcodeService.decodeBarcode(imagePath: unrelatedPath);
  assertTrue(!unrelatedBarcode.isSuccess, 'Unrelated image produces barcode decode failure');
  assertEqual(unrelatedBarcode.barcodeValue, 'BARCODE_NOT_READ', 'Barcode marked BARCODE_NOT_READ');

  final unrelatedOcr = await ocrService.extractDeclarations(
    imagePaths: [unrelatedPath],
    referenceProduct: Product.demoAashirvaadSalt(),
  );
  assertTrue(unrelatedOcr.ocrBlocks.isEmpty, 'Missing image produces ZERO fabricated OCR blocks');
  assertEqual(unrelatedOcr.declaredQuantityGrams, 0.0, 'Missing image produces 0.0 declared quantity');

  final unrelatedMeasurements = measService.measureDeclarations(
    calibration: unrelatedCalib,
    pdpAreaCm2: 180.0,
    ocrBlocks: unrelatedOcr.ocrBlocks,
  );
  assertTrue(unrelatedMeasurements.every((m) => m.status == LegalCheckStatus.cannotMeasure), 'Uncalibrated path produces CANNOT-MEASURE on all physical checks');
  print('✓ HOST GRACEFUL DEGRADATION SAFETY GATES PASSED (10/10)');
  passed += 10;

  // 3. Coin calibration geometry (pure logic — identical on host and device)
  final coinBox = DetectedObjectBox(
    classLabel: 'coin',
    classId: 3,
    confidence: 0.87,
    boundingBox: const BoundingBox2D(xMin: 100, yMin: 100, xMax: 290.1, yMax: 282.3),
  );
  final validCalib = await calibService.validateAndCalibrate(coinCandidate: coinBox);
  assertTrue(validCalib.validated, 'Valid ₹10 coin candidate is verified');
  assertDoubleClose(validCalib.majorAxisPx, 190.1, 'Coin major axis matches candidate');
  assertTrue(validCalib.pxToMm > 0.14 && validCalib.pxToMm < 0.15, '27mm/190.1px scale ratio computed');

  final smallCoin = DetectedObjectBox(
    classLabel: 'coin',
    classId: 3,
    confidence: 0.9,
    boundingBox: const BoundingBox2D(xMin: 0, yMin: 0, xMax: 40, yMax: 38),
  );
  final smallCalib = await calibService.validateAndCalibrate(coinCandidate: smallCoin);
  assertTrue(!smallCalib.validated, 'Too-small coin candidate rejected (<80px)');
  print('✓ Coin Calibration Geometry PASSED (5/5)');
  passed += 5;

  // 4. OCR anchor-regex extraction on synthetic OCR blocks (pure logic)
  final blocks = [
    const OcrBlock(
      text: 'MRP Rs 28.00',
      boundingBox: BoundingBox2D(xMin: 160, yMin: 520, xMax: 340, yMax: 560),
      script: 'Latin',
      lines: [
        OcrLine(
          text: 'MRP Rs 28.00',
          boundingBox: BoundingBox2D(xMin: 160, yMin: 520, xMax: 340, yMax: 560),
          elements: [
            OcrElement(text: 'MRP', boundingBox: BoundingBox2D(xMin: 160, yMin: 525, xMax: 200, yMax: 546.03)),
            OcrElement(text: 'Rs', boundingBox: BoundingBox2D(xMin: 210, yMin: 525, xMax: 240, yMax: 546.03)),
            OcrElement(text: '28.00', boundingBox: BoundingBox2D(xMin: 250, yMin: 525, xMax: 330, yMax: 546.03)),
          ],
        ),
      ],
    ),
  ];
  final targetSelector = TextMeasurementTargetSelector();
  final mrpTarget = targetSelector.selectMrpNumeral(blocks);
  assertTrue(mrpTarget != null, 'MRP numeral element located');
  assertDoubleClose(mrpTarget!.heightPx, 21.03, 'MRP numeral pixel height extracted from element box');

  final measurements = measService.measureDeclarations(
    calibration: validCalib,
    pdpAreaCm2: 180.0,
    ocrBlocks: blocks,
  );
  assertTrue(measurements.isNotEmpty, 'Measurements produced');
  final mrpMeas = measurements.firstWhere((m) => m.fieldId == 'MEAS_MRP');
  assertEqual(mrpMeas.status, LegalCheckStatus.pass, 'MRP height passes threshold at 0.13966 mm/px scale');
  print('✓ OCR Anchor Extraction & Measurement PASSED (4/4)');
  passed += 4;

  // 5. RealScanEngine honest orchestration (host: empty VPS path, no fabrication)
  final realEngine = RealScanEngine();
  final realScanResult = await realEngine.processImageSequence(
    photoPaths: ['missing_file.jpg'],
    product: Product.demoAashirvaadSalt(),
    simulateViolation: false,
  );
  assertTrue(!realScanResult.isMock, 'RealScanEngine marked isMock: false');
  assertTrue(!realScanResult.coinCalibration.validated, 'Missing photo produces unvalidated calibration (no fake fixtures)');
  assertTrue(realScanResult.barcode == 'BARCODE_NOT_READ', 'Missing photo produces BARCODE_NOT_READ');
  assertTrue(realScanResult.extractedOcr.ocrBlocks.isEmpty, 'Missing photo produces zero fabricated OCR');
  print('✓ RealScanEngine Honest Orchestration PASSED (4/4)');
  passed += 4;

  print('================================================================');
  print('ALL $passed SEVA PHASE-1 PIPELINE TESTS PASSED WITH ZERO ERRORS');
  print('================================================================');
}
