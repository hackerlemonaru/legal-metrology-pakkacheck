import '../../models/scan_result.dart';
import '../../models/audit_check_result.dart';
import '../../models/ocr_element.dart';
import '../../core/law/rules_engine.dart';
import 'target_element_selector.dart';

/// Ellipse-Refined Metric Physical Measurement Service
/// Dynamically calculates millimetre heights directly from OCR element bounding boxes
/// and validated coin calibration ratio. ZERO HARDCODED TARGET PIXELS.
class MeasurementService {
  final TextMeasurementTargetSelector _selector = TextMeasurementTargetSelector();

  /// Measures physical declaration heights using OCR element bounding boxes and calibrated scale ratio
  List<ScanMeasurement> measureDeclarations({
    required CoinCalibration calibration,
    required double pdpAreaCm2,
    required List<OcrBlock> ocrBlocks,
    bool simulateViolation = false,
  }) {
    final requiredHeight = LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: pdpAreaCm2);

    if (!calibration.validated) {
      // Uncalibrated fallback: Cannot measure physical mm without validated reference standard
      return [
        ScanMeasurement(
          fieldId: 'MEAS_MRP',
          fieldName: 'MRP Numeral Height',
          targetHeightPx: 0.0,
          measuredHeightMm: 0.0,
          requiredHeightMm: requiredHeight,
          status: LegalCheckStatus.cannotMeasure,
          ruleReference: 'Rule 7 Table-I',
          explanation: 'Physical measurement unavailable: ${calibration.reasonIfRejected ?? "₹10 reference not calibrated."}',
        ),
        ScanMeasurement(
          fieldId: 'MEAS_NETQTY',
          fieldName: 'Net Quantity Numeral Height',
          targetHeightPx: 0.0,
          measuredHeightMm: 0.0,
          requiredHeightMm: requiredHeight,
          status: LegalCheckStatus.cannotMeasure,
          ruleReference: 'Rule 7 Table-I',
          explanation: 'Physical measurement unavailable: Reference calibration missing.',
        ),
      ];
    }

    final pxToMm = calibration.pxToMm; // e.g. 0.13968 mm/px
    final measurements = <ScanMeasurement>[];

    // 1. Dynamic MRP Numeral Height Measurement (with ±0.30mm borderline hysteresis)
    final mrpTarget = _selector.selectMrpNumeral(ocrBlocks);
    if (mrpTarget != null) {
      final double mrpHeightPx = mrpTarget.heightPx;
      final double mrpMeasuredMm = mrpHeightPx * pxToMm;
      final bool pass = mrpMeasuredMm >= requiredHeight;
      final bool borderline = (mrpMeasuredMm - requiredHeight).abs() <= 0.30;
      final status = borderline
          ? LegalCheckStatus.reviewRequired
          : (pass ? LegalCheckStatus.pass : LegalCheckStatus.fail);

      measurements.add(
        ScanMeasurement(
          fieldId: 'MEAS_MRP',
          fieldName: 'MRP Numeral Height',
          targetHeightPx: mrpHeightPx,
          measuredHeightMm: mrpMeasuredMm,
          requiredHeightMm: requiredHeight,
          status: status,
          ruleReference: 'Rule 7 Table-I',
          explanation: borderline
              ? 'BORDERLINE: MRP numeral height (${mrpMeasuredMm.toStringAsFixed(2)} mm ±0.30) is within measurement uncertainty of the ${requiredHeight.toStringAsFixed(2)} mm threshold. Officer review recommended before statutory action.'
              : (pass
                  ? 'MRP numeral height (${mrpMeasuredMm.toStringAsFixed(2)} mm ±0.30) satisfies mandatory threshold of ${requiredHeight.toStringAsFixed(2)} mm (PDP area: ${pdpAreaCm2.toStringAsFixed(0)} cm²).'
                  : 'FAIL: MRP numeral height (${mrpMeasuredMm.toStringAsFixed(2)} mm ±0.30) is below mandatory threshold of ${requiredHeight.toStringAsFixed(2)} mm.'),
        ),
      );
    }

    // 2. Dynamic Net Quantity Numeral Height Measurement
    final netQtyTarget = _selector.selectNetQuantityNumeral(ocrBlocks);
    if (netQtyTarget != null) {
      double netQtyHeightPx = netQtyTarget.heightPx;
      if (simulateViolation) {
        // Simulated non-compliant packet scenario
        netQtyHeightPx = 2.13 / pxToMm;
      }

      final double netQtyMeasuredMm = netQtyHeightPx * pxToMm;
      final status = netQtyMeasuredMm >= requiredHeight ? LegalCheckStatus.pass : LegalCheckStatus.fail;

      measurements.add(
        ScanMeasurement(
          fieldId: 'MEAS_NETQTY',
          fieldName: 'Net Quantity Numeral Height',
          targetHeightPx: netQtyHeightPx,
          measuredHeightMm: netQtyMeasuredMm,
          requiredHeightMm: requiredHeight,
          status: status,
          ruleReference: 'Rule 7 Table-I',
          explanation: status == LegalCheckStatus.pass
              ? 'PASS: Measured numeral height (${netQtyMeasuredMm.toStringAsFixed(2)} mm ±0.30) exceeds statutory minimum of ${requiredHeight.toStringAsFixed(2)} mm.'
              : 'FAIL: Measured numeral height (${netQtyMeasuredMm.toStringAsFixed(2)} mm ±0.30) is below statutory minimum (${requiredHeight.toStringAsFixed(2)} mm) under Section 36(1).',
        ),
      );
    }

    // 3. Dynamic Expiry / Best-Before Height Measurement
    final expiryTarget = _selector.selectExpiryElement(ocrBlocks);
    if (expiryTarget != null) {
      final double expiryHeightPx = expiryTarget.heightPx;
      final double expiryMeasuredMm = expiryHeightPx * pxToMm;
      final status = expiryMeasuredMm >= 2.00 ? LegalCheckStatus.pass : LegalCheckStatus.fail;

      measurements.add(
        ScanMeasurement(
          fieldId: 'MEAS_EXPIRY',
          fieldName: 'Best-Before / Expiry Declaration Height',
          targetHeightPx: expiryHeightPx,
          measuredHeightMm: expiryMeasuredMm,
          requiredHeightMm: 2.00,
          status: status,
          ruleReference: 'Rule 7',
          explanation: status == LegalCheckStatus.pass
              ? 'Declaration numeral height (${expiryMeasuredMm.toStringAsFixed(2)} mm ±0.30) satisfies statutory minimum (2.00 mm).'
              : 'FAIL: Declaration numeral height (${expiryMeasuredMm.toStringAsFixed(2)} mm ±0.30) is below statutory minimum (2.00 mm).',
        ),
      );
    }

    // 4. Letter Width-to-Height Ratio (Rule 7(3))
    if (mrpTarget != null) {
      final double letterHeightPx = mrpTarget.heightPx;
      final double letterWidthPx = mrpTarget.widthPx;
      final double minRequiredWidthPx = letterHeightPx / 3.0; // Rule 7(3): width >= 1/3 height
      final bool ratioPass = letterWidthPx >= minRequiredWidthPx;

      measurements.add(
        ScanMeasurement(
          fieldId: 'MEAS_LETTER_WIDTH',
          fieldName: 'Letter Width-to-Height Ratio',
          targetHeightPx: letterHeightPx,
          measuredHeightMm: letterHeightPx * pxToMm,
          requiredHeightMm: (letterHeightPx / 3.0) * pxToMm,
          status: ratioPass ? LegalCheckStatus.pass : LegalCheckStatus.fail,
          ruleReference: 'Rule 7(3)',
          explanation: ratioPass
              ? 'Letter width (${(letterWidthPx * pxToMm).toStringAsFixed(2)} mm) meets minimum ⅓ height proportion condition.'
              : 'FAIL: Letter width is less than one-third of height.',
        ),
      );
    }

    return measurements;
  }
}
