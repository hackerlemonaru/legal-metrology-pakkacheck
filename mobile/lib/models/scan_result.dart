import 'audit_check_result.dart';
import 'ocr_element.dart';

enum QualityGrade {
  good,
  warning,
  blocking,
}

/// Bounding Box coordinates for object detection
class BoundingBox2D {
  final double xMin;
  final double yMin;
  final double xMax;
  final double yMax;

  const BoundingBox2D({
    required this.xMin,
    required this.yMin,
    required this.xMax,
    required this.yMax,
  });

  double get width => xMax - xMin;
  double get height => yMax - yMin;
  double get area => width * height;
}

/// Detected Class Label and Bounding Box
class DetectedObjectBox {
  final String classLabel; // 'pdp', 'barcode', 'nutrition_table', 'coin'
  final int classId;
  final double confidence;
  final BoundingBox2D boundingBox;

  const DetectedObjectBox({
    required this.classLabel,
    required this.classId,
    required this.confidence,
    required this.boundingBox,
  });
}

/// Assessment of captured image quality
class ImageQualityAssessment {
  final double focusScore;
  final double blurScore;
  final double tiltDegrees;
  final bool glareDetected;
  final QualityGrade grade;
  final bool isAcceptable;
  final String? advisoryNote;

  const ImageQualityAssessment({
    required this.focusScore,
    required this.blurScore,
    required this.tiltDegrees,
    required this.glareDetected,
    this.grade = QualityGrade.good,
    required this.isAcceptable,
    this.advisoryNote,
  });

  factory ImageQualityAssessment.optimal() {
    return const ImageQualityAssessment(
      focusScore: 0.94,
      blurScore: 0.06,
      tiltDegrees: 4.5,
      glareDetected: false,
      grade: QualityGrade.good,
      isAcceptable: true,
      advisoryNote: 'Image quality meets legal metrology inspection standards.',
    );
  }

  factory ImageQualityAssessment.warning({required String note}) {
    return ImageQualityAssessment(
      focusScore: 0.72,
      blurScore: 0.28,
      tiltDegrees: 11.0,
      glareDetected: false,
      grade: QualityGrade.warning,
      isAcceptable: true,
      advisoryNote: note,
    );
  }

  factory ImageQualityAssessment.blocking({required String note}) {
    return ImageQualityAssessment(
      focusScore: 0.30,
      blurScore: 0.70,
      tiltDegrees: 22.0,
      glareDetected: true,
      grade: QualityGrade.blocking,
      isAcceptable: false,
      advisoryNote: note,
    );
  }
}

/// ₹10 Bimetallic Coin Calibration Geometry
class CoinCalibration {
  final bool detected;
  final bool validated;
  final double majorAxisPx;
  final double minorAxisPx;
  final double pxToMm;
  final double ringRatio;
  final double tiltDegrees;
  final double confidence;
  final String? reasonIfRejected;
  final bool isMock;

  const CoinCalibration({
    required this.detected,
    required this.validated,
    required this.majorAxisPx,
    required this.minorAxisPx,
    required this.pxToMm,
    required this.ringRatio,
    required this.tiltDegrees,
    required this.confidence,
    this.reasonIfRejected,
    this.isMock = false,
  });

  factory CoinCalibration.uncalibrated({String reason = 'No physical reference coin detected.'}) {
    return CoinCalibration(
      detected: false,
      validated: false,
      majorAxisPx: 0.0,
      minorAxisPx: 0.0,
      pxToMm: 0.0,
      ringRatio: 0.0,
      tiltDegrees: 0.0,
      confidence: 0.0,
      reasonIfRejected: reason,
      isMock: false,
    );
  }

  factory CoinCalibration.mockValid() {
    return const CoinCalibration(
      detected: true,
      validated: true,
      majorAxisPx: 182.0,
      minorAxisPx: 178.0,
      pxToMm: 0.14835, // 27.0 mm / 182 px
      ringRatio: 0.66,
      tiltDegrees: 6.2,
      confidence: 0.96,
      isMock: true,
    );
  }

  factory CoinCalibration.realValid({
    required double majorAxisPx,
    required double minorAxisPx,
    required double ringRatio,
    required double tiltDegrees,
    required double confidence,
  }) {
    return CoinCalibration(
      detected: true,
      validated: true,
      majorAxisPx: majorAxisPx,
      minorAxisPx: minorAxisPx,
      pxToMm: 27.00 / majorAxisPx,
      ringRatio: ringRatio,
      tiltDegrees: tiltDegrees,
      confidence: confidence,
      isMock: false,
    );
  }
}

/// Line-Item Physical Sub-pixel Measurement
class ScanMeasurement {
  final String fieldId;
  final String fieldName;
  final double targetHeightPx;
  final double measuredHeightMm;
  final double requiredHeightMm;
  final double uncertaintyMm;
  final LegalCheckStatus status;
  final String ruleReference;
  final String explanation;

  const ScanMeasurement({
    required this.fieldId,
    required this.fieldName,
    required this.targetHeightPx,
    required this.measuredHeightMm,
    required this.requiredHeightMm,
    this.uncertaintyMm = 0.30,
    required this.status,
    required this.ruleReference,
    required this.explanation,
  });
}

/// Extracted Structured OCR Fields (Latin + Devanagari)
class ExtractedOcrData {
  String manufacturerName;
  String manufacturerAddress;
  String pinCode;
  String? phone;
  String? email;
  String genericName;
  String declaredQuantityStr;
  double declaredQuantityGrams;
  String declaredQuantityUnit;
  double observedQuantityGrams;
  double mpeGrams;
  String dateMfgPkd;
  double mrpInr;
  double sellingPriceInr;
  String consumerCareText;
  String countryOfOrigin;
  bool isVeg;
  bool isGm;
  String uspText;
  String dimensionsText;
  String expiryDate;
  bool isOfficerEdited;
  List<String> rawTextBlocks;
  List<OcrBlock> ocrBlocks;
  Map<String, double> fieldConfidences;

  ExtractedOcrData({
    required this.manufacturerName,
    required this.manufacturerAddress,
    required this.pinCode,
    this.phone,
    this.email,
    required this.genericName,
    required this.declaredQuantityStr,
    required this.declaredQuantityGrams,
    required this.declaredQuantityUnit,
    required this.observedQuantityGrams,
    required this.mpeGrams,
    required this.dateMfgPkd,
    required this.mrpInr,
    required this.sellingPriceInr,
    required this.consumerCareText,
    required this.countryOfOrigin,
    this.isVeg = true,
    this.isGm = false,
    required this.uspText,
    required this.dimensionsText,
    required this.expiryDate,
    this.isOfficerEdited = false,
    this.rawTextBlocks = const [],
    this.ocrBlocks = const [],
    this.fieldConfidences = const {},
  });

  ExtractedOcrData clone() {
    return ExtractedOcrData(
      manufacturerName: manufacturerName,
      manufacturerAddress: manufacturerAddress,
      pinCode: pinCode,
      phone: phone,
      email: email,
      genericName: genericName,
      declaredQuantityStr: declaredQuantityStr,
      declaredQuantityGrams: declaredQuantityGrams,
      declaredQuantityUnit: declaredQuantityUnit,
      observedQuantityGrams: observedQuantityGrams,
      mpeGrams: mpeGrams,
      dateMfgPkd: dateMfgPkd,
      mrpInr: mrpInr,
      sellingPriceInr: sellingPriceInr,
      consumerCareText: consumerCareText,
      countryOfOrigin: countryOfOrigin,
      isVeg: isVeg,
      isGm: isGm,
      uspText: uspText,
      dimensionsText: dimensionsText,
      expiryDate: expiryDate,
      isOfficerEdited: isOfficerEdited,
      rawTextBlocks: List.from(rawTextBlocks),
      ocrBlocks: List.from(ocrBlocks),
      fieldConfidences: Map.from(fieldConfidences),
    );
  }
}

/// Complete Output of the ScanEngine Pipeline
class ScanResult {
  final ImageQualityAssessment imageQuality;
  final List<DetectedObjectBox> detectedObjects;
  final CoinCalibration coinCalibration;
  final ExtractedOcrData extractedOcr;
  final String barcode;
  final List<ScanMeasurement> measurements;
  final bool isMock;
  final String modelVersion;
  final DateTime timestamp;
  final int executionTimeMs;
  final String? errorMessage;

  const ScanResult({
    required this.imageQuality,
    this.detectedObjects = const [],
    required this.coinCalibration,
    required this.extractedOcr,
    required this.barcode,
    required this.measurements,
    this.isMock = false,
    this.modelVersion = 'yolo11n-rdd-v1-fp16',
    required this.timestamp,
    required this.executionTimeMs,
    this.errorMessage,
  });
}
