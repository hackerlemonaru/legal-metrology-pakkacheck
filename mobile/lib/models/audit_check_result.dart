enum LegalCheckStatus {
  pass,
  fail,
  warning,
  reviewRequired,
  undetected,
  notApplicable,
  notMeasured,
  cannotMeasure;

  static LegalCheckStatus fromString(String val) {
    switch (val.toUpperCase()) {
      case 'FAIL':
        return LegalCheckStatus.fail;
      case 'WARNING':
      case 'WARN':
        return LegalCheckStatus.warning;
      case 'REVIEW_REQUIRED':
      case 'REVIEW':
        return LegalCheckStatus.reviewRequired;
      case 'UNDETECTED':
        return LegalCheckStatus.undetected;
      case 'NOT_APPLICABLE':
      case 'NA':
        return LegalCheckStatus.notApplicable;
      case 'NOT_MEASURED':
        return LegalCheckStatus.notMeasured;
      case 'CANNOT_MEASURE':
        return LegalCheckStatus.cannotMeasure;
      case 'PASS':
      default:
        return LegalCheckStatus.pass;
    }
  }

  String toDbString() {
    switch (this) {
      case LegalCheckStatus.pass:
        return 'PASS';
      case LegalCheckStatus.fail:
        return 'FAIL';
      case LegalCheckStatus.warning:
        return 'WARNING';
      case LegalCheckStatus.reviewRequired:
        return 'REVIEW_REQUIRED';
      case LegalCheckStatus.undetected:
        return 'UNDETECTED';
      case LegalCheckStatus.notApplicable:
        return 'NOT_APPLICABLE';
      case LegalCheckStatus.notMeasured:
        return 'NOT_MEASURED';
      case LegalCheckStatus.cannotMeasure:
        return 'CANNOT_MEASURE';
    }
  }
}

/// Line-item Legal Check Result
class AuditCheckResult {
  final String id;
  final String auditId;
  final int sectionNumber;
  final String sectionTitle;
  final String checkId;
  final String checkName;
  final String ruleReference;
  final LegalCheckStatus status;
  final String? observedValue;
  final String? requiredValue;
  final double? measuredPx;
  final double? measuredMm;
  final double uncertaintyMm;
  final String whyExplanation;
  final String? source;
  final double? confidence;
  final bool isViolation;

  const AuditCheckResult({
    required this.id,
    required this.auditId,
    required this.sectionNumber,
    required this.sectionTitle,
    required this.checkId,
    required this.checkName,
    required this.ruleReference,
    required this.status,
    this.observedValue,
    this.requiredValue,
    this.measuredPx,
    this.measuredMm,
    this.uncertaintyMm = 0.30,
    required this.whyExplanation,
    this.source,
    this.confidence,
    this.isViolation = false,
  });

  factory AuditCheckResult.fromJson(Map<String, dynamic> json) {
    return AuditCheckResult(
      id: json['id'] as String? ?? '',
      auditId: json['audit_id'] as String? ?? '',
      sectionNumber: (json['section_number'] as num?)?.toInt() ?? 1,
      sectionTitle: json['section_title'] as String? ?? '',
      checkId: json['check_id'] as String? ?? '',
      checkName: json['check_name'] as String? ?? '',
      ruleReference: json['rule_reference'] as String? ?? '',
      status: LegalCheckStatus.fromString(json['status'] as String? ?? 'PASS'),
      observedValue: json['observed_value'] as String?,
      requiredValue: json['required_value'] as String?,
      measuredPx: (json['measured_px'] as num?)?.toDouble(),
      measuredMm: (json['measured_mm'] as num?)?.toDouble(),
      uncertaintyMm: (json['uncertainty_mm'] as num?)?.toDouble() ?? 0.30,
      whyExplanation: json['why_explanation'] as String? ?? '',
      source: json['source'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble(),
      isViolation: json['is_violation'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'audit_id': auditId,
      'section_number': sectionNumber,
      'section_title': sectionTitle,
      'check_id': checkId,
      'check_name': checkName,
      'rule_reference': ruleReference,
      'status': status.toDbString(),
      'observed_value': observedValue,
      'required_value': requiredValue,
      'measured_px': measuredPx,
      'measured_mm': measuredMm,
      'uncertainty_mm': uncertaintyMm,
      'why_explanation': whyExplanation,
      'source': source,
      'confidence': confidence,
      'is_violation': isViolation,
    };
  }
}
