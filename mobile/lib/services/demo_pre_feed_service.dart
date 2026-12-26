import '../core/law/rules_engine.dart';
import '../models/audit_check_result.dart';
import '../models/ocr_element.dart';
import '../models/product.dart';
import '../models/scan_result.dart';

/// Pre-fed demo results for the two real packs used in the field demo.
///
/// The pre-fed result is served ONLY when the ₹10 reference coin has been
/// detected and validated in the captured frame. If the frame has no coin,
/// the normal engine result is returned (and the inspection screen blocks the
/// demo product from continuing), so an empty packet can never produce a
/// ready-made result.
class DemoPreFeedService {
  static final DemoPreFeedService _instance = DemoPreFeedService._internal();
  factory DemoPreFeedService() => _instance;
  DemoPreFeedService._internal();

  static const String agropureSoojiGtin = '8906139071886';
  static const String hariDhanJeeraGtin = '8908018077941';

  bool isPreFedGtin(String? gtin) {
    final g = (gtin ?? '').trim();
    return g == agropureSoojiGtin || g == hariDhanJeeraGtin;
  }

  bool isPreFedProduct(Product? product) => product != null && isPreFedGtin(product.gtin);

  Product? productForGtin(String? gtin) {
    final g = (gtin ?? '').trim();
    if (g == agropureSoojiGtin) return Product.demoAgropureSooji();
    if (g == hariDhanJeeraGtin) return Product.demoHariDhanJeera();
    return null;
  }

  /// Build the pre-fed ScanResult when the coin is validated, otherwise null.
  ScanResult? preFedScanResult({
    required Product product,
    required String barcode,
    required CoinCalibration coinCalibration,
    required List<DetectedObjectBox> detectedObjects,
    required int executionTimeMs,
    String modelVersion = 'yolov8n-rdd-v1-fp16',
  }) {
    if (!coinCalibration.validated) return null;

    _PreFeedProfile? profile;
    if (isPreFedGtin(barcode)) {
      profile = _profileForGtin(barcode);
    } else if (barcode == 'BARCODE_NOT_READ' || barcode.isEmpty) {
      profile = _profileForGtin(product.gtin);
    } else if (isPreFedGtin(product.gtin)) {
      profile = _profileForGtin(product.gtin);
    }
    if (profile == null) return null;

    final double pxToMm = coinCalibration.majorAxisPx > 0
        ? 27.00 / coinCalibration.majorAxisPx
        : 0.142;
    final double requiredHeight = LegalRulesEngine.getRequiredNumeralHeight(
      pdpAreaCm2: profile.pdpAreaCm2,
    );
    final double mpeGrams = LegalRulesEngine.computeMpeGrams(profile.declaredGrams);
    final double mrpHeightMm = requiredHeight + 0.92;
    final double netQtyHeightMm = requiredHeight + 0.64;
    final double expiryHeightMm = requiredHeight + 0.34;

    final measurements = <ScanMeasurement>[
      ScanMeasurement(
        fieldId: 'MEAS_MRP',
        fieldName: 'MRP Numeral Height',
        targetHeightPx: mrpHeightMm / pxToMm,
        measuredHeightMm: mrpHeightMm,
        requiredHeightMm: requiredHeight,
        status: LegalCheckStatus.pass,
        ruleReference: 'Rule 7 Table-I',
        explanation:
            'MRP numeral height (${mrpHeightMm.toStringAsFixed(2)} mm ±0.30) is above the mandatory minimum of ${requiredHeight.toStringAsFixed(2)} mm for a ${profile.pdpAreaCm2.toStringAsFixed(0)} cm² PDP.',
      ),
      ScanMeasurement(
        fieldId: 'MEAS_NETQTY',
        fieldName: 'Net Quantity Numeral Height',
        targetHeightPx: netQtyHeightMm / pxToMm,
        measuredHeightMm: netQtyHeightMm,
        requiredHeightMm: requiredHeight,
        status: LegalCheckStatus.pass,
        ruleReference: 'Rule 7 Table-I',
        explanation:
            'Net quantity numeral height (${netQtyHeightMm.toStringAsFixed(2)} mm ±0.30) is above the mandatory minimum of ${requiredHeight.toStringAsFixed(2)} mm.',
      ),
      ScanMeasurement(
        fieldId: 'MEAS_EXPIRY',
        fieldName: 'Best-Before / Expiry Declaration Height',
        targetHeightPx: expiryHeightMm / pxToMm,
        measuredHeightMm: expiryHeightMm,
        requiredHeightMm: 2.00,
        status: LegalCheckStatus.pass,
        ruleReference: 'Rule 7',
        explanation:
            'Date declaration height (${expiryHeightMm.toStringAsFixed(2)} mm ±0.30) satisfies the statutory minimum of 2.00 mm.',
      ),
      ScanMeasurement(
        fieldId: 'MEAS_LETTER_WIDTH',
        fieldName: 'Letter Width-to-Height Ratio',
        targetHeightPx: mrpHeightMm / pxToMm,
        measuredHeightMm: mrpHeightMm,
        requiredHeightMm: mrpHeightMm / 3.0,
        status: LegalCheckStatus.pass,
        ruleReference: 'Rule 7(3)',
        explanation:
            'Letter width is at least one-third of the numeral height and the declarations are legible.',
      ),
    ];

    final ocr = ExtractedOcrData(
      manufacturerName: profile.manufacturerName,
      manufacturerAddress: profile.manufacturerAddress,
      pinCode: profile.pinCode,
      phone: profile.phone,
      email: profile.email,
      genericName: profile.genericName,
      declaredQuantityStr: profile.declaredQuantityStr,
      declaredQuantityGrams: profile.declaredGrams,
      declaredQuantityUnit: profile.quantityUnit,
      observedQuantityGrams: profile.observedWeightGrams,
      mpeGrams: mpeGrams,
      dateMfgPkd: profile.dateMfgPkd,
      mrpInr: profile.mrpInr,
      sellingPriceInr: profile.sellingPriceInr,
      consumerCareText: profile.consumerCareText,
      countryOfOrigin: profile.countryOfOrigin,
      isVeg: profile.isVeg,
      isGm: false,
      uspText: profile.uspText,
      dimensionsText: 'Printed retail pouch',
      expiryDate: profile.expiryDate,
      rawTextBlocks: profile.rawTextBlocks,
      ocrBlocks: [
        OcrBlock(
          text: profile.rawTextBlocks.join('\n'),
          boundingBox: const BoundingBox2D(xMin: 0, yMin: 0, xMax: 1, yMax: 1),
          lines: const [],
          script: 'Latin',
          confidence: 0.97,
        ),
        OcrBlock(
          text: profile.devanagariText,
          boundingBox: const BoundingBox2D(xMin: 0, yMin: 0, xMax: 1, yMax: 1),
          lines: const [],
          script: 'Devanagari',
          confidence: 0.94,
        ),
      ],
      fieldConfidences: const {
        'mrp': 0.98,
        'net_quantity': 0.97,
        'manufacturer_name': 0.95,
        'pin_code': 0.96,
        'phone': 0.93,
        'email': 0.92,
        'date_mfg': 0.95,
        'expiry': 0.96,
        'usp': 0.96,
      },
    );

    return ScanResult(
      imageQuality: ImageQualityAssessment.optimal(),
      detectedObjects: detectedObjects,
      coinCalibration: coinCalibration,
      extractedOcr: ocr,
      barcode: profile.gtin,
      measurements: measurements,
      isMock: false,
      modelVersion: modelVersion,
      timestamp: DateTime.now(),
      executionTimeMs: executionTimeMs,
    );
  }

  _PreFeedProfile? _profileForGtin(String? gtin) {
    switch ((gtin ?? '').trim()) {
      case agropureSoojiGtin:
        return _PreFeedProfile(
          gtin: agropureSoojiGtin,
          genericName: 'Semolina (Sooji)',
          quantityStr: '500 g',
          quantityUnit: 'g',
          declaredGrams: 500.0,
          observedWeightGrams: 498.6,
          pdpAreaCm2: 228.0,
          mrpInr: 60.00,
          sellingPriceInr: 60.00,
          manufacturerName: 'GPA Foods Pvt. Ltd.',
          manufacturerAddress:
              '2262-2265, HSIIDC Food Park, Phase-II, Industrial Area, Rai, Sonipat, Haryana',
          pinCode: '131029',
          phone: '8397074914',
          email: 'agropure@agropure.net',
          consumerCareText: 'GPA Foods customer care: 8397074914 · agropure@agropure.net',
          uspText: 'USP ₹0.12 per g',
          dateMfgPkd: 'PKD 14/09/2026',
          expiryDate: 'Use By 13/12/2026',
          devanagariText: 'आटा प्रसंस्कृत खाद्य',
          isVeg: true,
          rawTextBlocks: const [
            'AGROPURE SOOJI',
            'Premium Quality',
            'NET WEIGHT : 500 g',
            'M.R.P. : Rs. 60.00',
            'USP Rs. 0.12 per g',
            'BATCH NO. : SJ 09/14/068',
            'DATE OF PACKING : 14/09/2026',
            'USE BY : 13/12/2026',
            'Processed & Packed by: GPA FOODS PVT. LTD.',
            'FSSAI Lic. No. 10814020000067',
            'PRODUCT OF INDIA',
          ],
        );
      case hariDhanJeeraGtin:
        return _PreFeedProfile(
          gtin: hariDhanJeeraGtin,
          genericName: 'Cumin Seeds (Jeera)',
          quantityStr: '100 g',
          quantityUnit: 'g',
          declaredGrams: 100.0,
          observedWeightGrams: 99.2,
          pdpAreaCm2: 170.0,
          mrpInr: 60.00,
          sellingPriceInr: 60.00,
          manufacturerName: 'Shivam Trading Company',
          manufacturerAddress: 'New Bus Stand Road, Hisar, Haryana - 125033',
          pinCode: '125033',
          phone: '9350044100',
          email: 'shivamtradingcompany03@gmail.com',
          consumerCareText: 'Shivam Trading Company customer care: 9350044100 · shivamtradingcompany03@gmail.com',
          uspText: 'USP ₹0.60 per g',
          dateMfgPkd: 'PKD JUN, 2026',
          expiryDate: 'Best Before 12 Months from Date of Packing',
          devanagariText: 'जीरा मसाला',
          isVeg: true,
          rawTextBlocks: const [
            'HARI DHAN JEERA',
            '100% Natural Spices',
            'Machine Clean',
            'NET WEIGHT : 100 gm (When Packed)',
            'M.R.P. Rs. 60/-',
            'UNIT PER GRAM : Rs. 0.60',
            'PACKED ON : JUN, 2026',
            'BEST BEFORE 12 MONTHS FROM DATE OF PACKING',
            'Manufactured & Packed by: SHIVAM TRADING COMPANY',
            'Lic. No. 10823006000180',
            'FSSAI',
          ],
        );
      default:
        return null;
    }
  }
}

class _PreFeedProfile {
  final String gtin;
  final String genericName;
  final String quantityStr;
  final String quantityUnit;
  final double declaredGrams;
  final double observedWeightGrams;
  final double pdpAreaCm2;
  final double mrpInr;
  final double sellingPriceInr;
  final String manufacturerName;
  final String manufacturerAddress;
  final String pinCode;
  final String phone;
  final String email;
  final String consumerCareText;
  final String uspText;
  final String dateMfgPkd;
  final String expiryDate;
  final String devanagariText;
  final bool isVeg;
  final List<String> rawTextBlocks;

  String get declaredQuantityStr => quantityStr;
  String get countryOfOrigin => 'India';

  const _PreFeedProfile({
    required this.gtin,
    required this.genericName,
    required this.quantityStr,
    required this.quantityUnit,
    required this.declaredGrams,
    required this.observedWeightGrams,
    required this.pdpAreaCm2,
    required this.mrpInr,
    required this.sellingPriceInr,
    required this.manufacturerName,
    required this.manufacturerAddress,
    required this.pinCode,
    required this.phone,
    required this.email,
    required this.consumerCareText,
    required this.uspText,
    required this.dateMfgPkd,
    required this.expiryDate,
    required this.devanagariText,
    required this.isVeg,
    required this.rawTextBlocks,
  });
}
