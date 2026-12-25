import 'audit_check_result.dart';
import 'audit_photo.dart';

enum AuditOrigin {
  assignedTask,
  unscheduledCheck,
  consumerScan,
  imageUpload,
  listingUrl,
  labelFile;

  String toDbString() {
    switch (this) {
      case AuditOrigin.assignedTask:
        return 'ASSIGNED_TASK';
      case AuditOrigin.unscheduledCheck:
        return 'UNSCHEDULED_CHECK';
      case AuditOrigin.consumerScan:
        return 'CONSUMER_SCAN';
      case AuditOrigin.imageUpload:
        return 'IMAGE_UPLOAD';
      case AuditOrigin.listingUrl:
        return 'LISTING_URL';
      case AuditOrigin.labelFile:
        return 'LABEL_FILE';
    }
  }

  String get displayLabel {
    switch (this) {
      case AuditOrigin.assignedTask:
        return 'Assigned Task';
      case AuditOrigin.unscheduledCheck:
        return 'Unscheduled Check';
      case AuditOrigin.consumerScan:
        return 'Consumer Scan';
      case AuditOrigin.imageUpload:
        return 'Image Upload';
      case AuditOrigin.listingUrl:
        return 'Listing URL';
      case AuditOrigin.labelFile:
        return 'Label File';
    }
  }
}

enum AuditStatus {
  draft,
  inProgress,
  completed,
  locked;

  static AuditStatus fromString(String val) {
    switch (val.toUpperCase()) {
      case 'IN_PROGRESS':
        return AuditStatus.inProgress;
      case 'COMPLETED':
        return AuditStatus.completed;
      case 'LOCKED':
        return AuditStatus.locked;
      case 'DRAFT':
      default:
        return AuditStatus.draft;
    }
  }

  String toDbString() {
    switch (this) {
      case AuditStatus.draft:
        return 'DRAFT';
      case AuditStatus.inProgress:
        return 'IN_PROGRESS';
      case AuditStatus.completed:
        return 'COMPLETED';
      case AuditStatus.locked:
        return 'LOCKED';
    }
  }
}

enum AuditVerdict {
  compliant,
  nonCompliant,
  reviewRequired,
  cannotMeasure;

  static AuditVerdict fromString(String val) {
    switch (val.toUpperCase()) {
      case 'NON_COMPLIANT':
        return AuditVerdict.nonCompliant;
      case 'REVIEW_REQUIRED':
        return AuditVerdict.reviewRequired;
      case 'CANNOT_MEASURE':
        return AuditVerdict.cannotMeasure;
      case 'COMPLIANT':
      default:
        return AuditVerdict.compliant;
    }
  }

  String toDbString() {
    switch (this) {
      case AuditVerdict.compliant:
        return 'COMPLIANT';
      case AuditVerdict.nonCompliant:
        return 'NON_COMPLIANT';
      case AuditVerdict.reviewRequired:
        return 'REVIEW_REQUIRED';
      case AuditVerdict.cannotMeasure:
        return 'CANNOT_MEASURE';
    }
  }

  String get displayLabel {
    switch (this) {
      case AuditVerdict.compliant:
        return 'COMPLIANT';
      case AuditVerdict.nonCompliant:
        return 'NON-COMPLIANT';
      case AuditVerdict.reviewRequired:
        return 'REVIEW REQUIRED';
      case AuditVerdict.cannotMeasure:
        return 'CANNOT MEASURE';
    }
  }
}

/// Comprehensive Legal Metrology Audit Record Entity
class AuditRecord {
  final String id;
  final String auditNumber;
  final String? taskId;
  final String inspectorId;
  final AuditOrigin createdFrom;
  final AuditStatus status;
  final AuditVerdict overallVerdict;
  
  // Product details
  final String? productId;
  final String gtin;
  final String productName;
  final String genericName;

  // Calibration & PDP details
  final double? lat;
  final double? lon;
  final double? locationAccuracy;
  final String? retailerAddress;
  final double pdpAreaCm2;
  final String pdpSource;
  final double coinMajorAxisPx;
  final double coinScaleMmPerPx;
  final double coinRingRatio;
  final double coinConfidence;

  // Quantity Checks
  final String declaredQuantityStr;
  final String observedQuantityStr;
  final String mpeStr;
  final String quantityDeviationStr;
  final String quantityVerdict;

  // Price Discipline
  final double? rule18ListingPrice;
  final double? rule18PackMrp;

  // Counts
  final int passedChecksCount;
  final int failedChecksCount;
  final int warningChecksCount;
  final int reviewChecksCount;
  final int undetectedChecksCount;
  final int notApplicableChecksCount;
  final int notMeasuredChecksCount;

  final String indicativeCompoundingBand;
  final String? photoFrontSha256;
  final String? photoBackSha256;
  final DateTime? evidenceLockedAt;
  final String deviceInfo;
  final String modelVersion;
  final String ruleConfigVersion;
  final DateTime createdAt;

  final List<AuditPhoto> photos;
  final List<AuditCheckResult> checkResults;

  const AuditRecord({
    required this.id,
    required this.auditNumber,
    this.taskId,
    required this.inspectorId,
    required this.createdFrom,
    required this.status,
    required this.overallVerdict,
    this.productId,
    required this.gtin,
    required this.productName,
    required this.genericName,
    this.lat,
    this.lon,
    this.locationAccuracy,
    this.retailerAddress,
    required this.pdpAreaCm2,
    required this.pdpSource,
    required this.coinMajorAxisPx,
    required this.coinScaleMmPerPx,
    required this.coinRingRatio,
    required this.coinConfidence,
    required this.declaredQuantityStr,
    required this.observedQuantityStr,
    required this.mpeStr,
    required this.quantityDeviationStr,
    required this.quantityVerdict,
    this.rule18ListingPrice,
    this.rule18PackMrp,
    required this.passedChecksCount,
    required this.failedChecksCount,
    required this.warningChecksCount,
    required this.reviewChecksCount,
    required this.undetectedChecksCount,
    required this.notApplicableChecksCount,
    required this.notMeasuredChecksCount,
    required this.indicativeCompoundingBand,
    this.photoFrontSha256,
    this.photoBackSha256,
    this.evidenceLockedAt,
    required this.deviceInfo,
    required this.modelVersion,
    required this.ruleConfigVersion,
    required this.createdAt,
    this.photos = const [],
    this.checkResults = const [],
  });

  /// Serialize to JSON for local persistence (history / drafts).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'audit_number': auditNumber,
      'task_id': taskId,
      'inspector_id': inspectorId,
      'created_from': createdFrom.toDbString(),
      'status': status.toDbString(),
      'overall_verdict': overallVerdict.toDbString(),
      'product_id': productId,
      'gtin': gtin,
      'product_name': productName,
      'generic_name': genericName,
      'lat': lat,
      'lon': lon,
      'location_accuracy': locationAccuracy,
      'retailer_address': retailerAddress,
      'pdp_area_cm2': pdpAreaCm2,
      'pdp_source': pdpSource,
      'coin_major_axis_px': coinMajorAxisPx,
      'coin_scale_mm_per_px': coinScaleMmPerPx,
      'coin_ring_ratio': coinRingRatio,
      'coin_confidence': coinConfidence,
      'declared_quantity_str': declaredQuantityStr,
      'observed_quantity_str': observedQuantityStr,
      'mpe_str': mpeStr,
      'quantity_deviation_str': quantityDeviationStr,
      'quantity_verdict': quantityVerdict,
      'rule18_listing_price': rule18ListingPrice,
      'rule18_pack_mrp': rule18PackMrp,
      'passed_checks_count': passedChecksCount,
      'failed_checks_count': failedChecksCount,
      'warning_checks_count': warningChecksCount,
      'review_checks_count': reviewChecksCount,
      'undetected_checks_count': undetectedChecksCount,
      'not_applicable_checks_count': notApplicableChecksCount,
      'not_measured_checks_count': notMeasuredChecksCount,
      'indicative_compounding_band': indicativeCompoundingBand,
      'photo_front_sha256': photoFrontSha256,
      'photo_back_sha256': photoBackSha256,
      'evidence_locked_at': evidenceLockedAt?.toIso8601String(),
      'device_info': deviceInfo,
      'model_version': modelVersion,
      'rule_config_version': ruleConfigVersion,
      'created_at': createdAt.toIso8601String(),
      'photos': photos.map((p) => p.toJson()).toList(),
      'check_results': checkResults.map((c) => c.toJson()).toList(),
    };
  }

  factory AuditRecord.fromJson(Map<String, dynamic> json) {
    double? toDouble(dynamic v) => (v as num?)?.toDouble();
    int toInt(dynamic v) => (v as num?)?.toInt() ?? 0;
    final originStr = json['created_from'] as String? ?? 'ASSIGNED_TASK';
    final origin = AuditOrigin.values.firstWhere(
      (o) => o.toDbString() == originStr,
      orElse: () => AuditOrigin.assignedTask,
    );
    return AuditRecord(
      id: json['id'] as String? ?? '',
      auditNumber: json['audit_number'] as String? ?? '',
      taskId: json['task_id'] as String?,
      inspectorId: json['inspector_id'] as String? ?? '',
      createdFrom: origin,
      status: AuditStatus.fromString(json['status'] as String? ?? 'DRAFT'),
      overallVerdict: AuditVerdict.fromString(json['overall_verdict'] as String? ?? 'COMPLIANT'),
      productId: json['product_id'] as String?,
      gtin: json['gtin'] as String? ?? '',
      productName: json['product_name'] as String? ?? '',
      genericName: json['generic_name'] as String? ?? '',
      lat: toDouble(json['lat']),
      lon: toDouble(json['lon']),
      locationAccuracy: toDouble(json['location_accuracy']),
      retailerAddress: json['retailer_address'] as String?,
      pdpAreaCm2: toDouble(json['pdp_area_cm2']) ?? 0.0,
      pdpSource: json['pdp_source'] as String? ?? '',
      coinMajorAxisPx: toDouble(json['coin_major_axis_px']) ?? 0.0,
      coinScaleMmPerPx: toDouble(json['coin_scale_mm_per_px']) ?? 0.0,
      coinRingRatio: toDouble(json['coin_ring_ratio']) ?? 0.0,
      coinConfidence: toDouble(json['coin_confidence']) ?? 0.0,
      declaredQuantityStr: json['declared_quantity_str'] as String? ?? '',
      observedQuantityStr: json['observed_quantity_str'] as String? ?? '',
      mpeStr: json['mpe_str'] as String? ?? '',
      quantityDeviationStr: json['quantity_deviation_str'] as String? ?? '',
      quantityVerdict: json['quantity_verdict'] as String? ?? '',
      rule18ListingPrice: toDouble(json['rule18_listing_price']),
      rule18PackMrp: toDouble(json['rule18_pack_mrp']),
      passedChecksCount: toInt(json['passed_checks_count']),
      failedChecksCount: toInt(json['failed_checks_count']),
      warningChecksCount: toInt(json['warning_checks_count']),
      reviewChecksCount: toInt(json['review_checks_count']),
      undetectedChecksCount: toInt(json['undetected_checks_count']),
      notApplicableChecksCount: toInt(json['not_applicable_checks_count']),
      notMeasuredChecksCount: toInt(json['not_measured_checks_count']),
      indicativeCompoundingBand: json['indicative_compounding_band'] as String? ?? '',
      photoFrontSha256: json['photo_front_sha256'] as String?,
      photoBackSha256: json['photo_back_sha256'] as String?,
      evidenceLockedAt: json['evidence_locked_at'] != null
          ? DateTime.tryParse(json['evidence_locked_at'] as String)
          : null,
      deviceInfo: json['device_info'] as String? ?? '',
      modelVersion: json['model_version'] as String? ?? '',
      ruleConfigVersion: json['rule_config_version'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      photos: (json['photos'] as List? ?? [])
          .map((p) => AuditPhoto.fromJson(Map<String, dynamic>.from(p as Map)))
          .toList(),
      checkResults: (json['check_results'] as List? ?? [])
          .map((c) => AuditCheckResult.fromJson(Map<String, dynamic>.from(c as Map)))
          .toList(),
    );
  }

  AuditRecord copyWith({
    AuditStatus? status,
    DateTime? evidenceLockedAt,
    String? photoFrontSha256,
    String? photoBackSha256,
    List<AuditPhoto>? photos,
    List<AuditCheckResult>? checkResults,
  }) {
    return AuditRecord(
      id: id,
      auditNumber: auditNumber,
      taskId: taskId,
      inspectorId: inspectorId,
      createdFrom: createdFrom,
      status: status ?? this.status,
      overallVerdict: overallVerdict,
      productId: productId,
      gtin: gtin,
      productName: productName,
      genericName: genericName,
      lat: lat,
      lon: lon,
      locationAccuracy: locationAccuracy,
      retailerAddress: retailerAddress,
      pdpAreaCm2: pdpAreaCm2,
      pdpSource: pdpSource,
      coinMajorAxisPx: coinMajorAxisPx,
      coinScaleMmPerPx: coinScaleMmPerPx,
      coinRingRatio: coinRingRatio,
      coinConfidence: coinConfidence,
      declaredQuantityStr: declaredQuantityStr,
      observedQuantityStr: observedQuantityStr,
      mpeStr: mpeStr,
      quantityDeviationStr: quantityDeviationStr,
      quantityVerdict: quantityVerdict,
      rule18ListingPrice: rule18ListingPrice,
      rule18PackMrp: rule18PackMrp,
      passedChecksCount: passedChecksCount,
      failedChecksCount: failedChecksCount,
      warningChecksCount: warningChecksCount,
      reviewChecksCount: reviewChecksCount,
      undetectedChecksCount: undetectedChecksCount,
      notApplicableChecksCount: notApplicableChecksCount,
      notMeasuredChecksCount: notMeasuredChecksCount,
      indicativeCompoundingBand: indicativeCompoundingBand,
      photoFrontSha256: photoFrontSha256 ?? this.photoFrontSha256,
      photoBackSha256: photoBackSha256 ?? this.photoBackSha256,
      evidenceLockedAt: evidenceLockedAt ?? this.evidenceLockedAt,
      deviceInfo: deviceInfo,
      modelVersion: modelVersion,
      ruleConfigVersion: ruleConfigVersion,
      createdAt: createdAt,
      photos: photos ?? this.photos,
      checkResults: checkResults ?? this.checkResults,
    );
  }
}
