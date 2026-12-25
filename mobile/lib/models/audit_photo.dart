enum AuditPhotoType {
  backBarcode,
  frontDeclarations,
  sidePanel,
  nutritionPanel,
  scaleDisplay,
  violationCloseup,
  additionalEvidence;

  String toDbString() {
    switch (this) {
      case AuditPhotoType.backBarcode:
        return 'BACK_BARCODE';
      case AuditPhotoType.frontDeclarations:
        return 'FRONT_DECLARATIONS';
      case AuditPhotoType.sidePanel:
        return 'SIDE_PANEL';
      case AuditPhotoType.nutritionPanel:
        return 'NUTRITION_PANEL';
      case AuditPhotoType.scaleDisplay:
        return 'SCALE_DISPLAY';
      case AuditPhotoType.violationCloseup:
        return 'VIOLATION_CLOSEUP';
      case AuditPhotoType.additionalEvidence:
        return 'ADDITIONAL_EVIDENCE';
    }
  }

  String get displayLabel {
    switch (this) {
      case AuditPhotoType.backBarcode:
        return 'Photo 1 — Back (₹10 Coin + Barcode)';
      case AuditPhotoType.frontDeclarations:
        return 'Photo 2 — Front (₹10 Coin + Declarations)';
      case AuditPhotoType.sidePanel:
        return 'Side Panel Evidence';
      case AuditPhotoType.nutritionPanel:
        return 'Nutrition & Ingredients Panel';
      case AuditPhotoType.scaleDisplay:
        return 'Calibrated Scale Weight Display';
      case AuditPhotoType.violationCloseup:
        return 'Violation Close-Up';
      case AuditPhotoType.additionalEvidence:
        return 'Additional Evidence Photo';
    }
  }
}

/// Dynamic Evidence Photo Entity (Min 2 required, dynamically expandable)
class AuditPhoto {
  final String id;
  final String auditId;
  final AuditPhotoType photoType;
  final String photoUrl;
  final String sha256Hash;
  final String? notes;
  final DateTime createdAt;

  const AuditPhoto({
    required this.id,
    required this.auditId,
    required this.photoType,
    required this.photoUrl,
    required this.sha256Hash,
    this.notes,
    required this.createdAt,
  });

  factory AuditPhoto.fromJson(Map<String, dynamic> json) {
    return AuditPhoto(
      id: json['id'] as String? ?? '',
      auditId: json['audit_id'] as String? ?? '',
      photoType: _parsePhotoType(json['photo_type'] as String? ?? 'ADDITIONAL_EVIDENCE'),
      photoUrl: json['photo_url'] as String? ?? '',
      sha256Hash: json['sha256_hash'] as String? ?? '',
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  static AuditPhotoType _parsePhotoType(String val) {
    switch (val.toUpperCase()) {
      case 'BACK_BARCODE':
        return AuditPhotoType.backBarcode;
      case 'FRONT_DECLARATIONS':
        return AuditPhotoType.frontDeclarations;
      case 'SIDE_PANEL':
        return AuditPhotoType.sidePanel;
      case 'NUTRITION_PANEL':
        return AuditPhotoType.nutritionPanel;
      case 'SCALE_DISPLAY':
        return AuditPhotoType.scaleDisplay;
      case 'VIOLATION_CLOSEUP':
        return AuditPhotoType.violationCloseup;
      case 'ADDITIONAL_EVIDENCE':
      default:
        return AuditPhotoType.additionalEvidence;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'audit_id': auditId,
      'photo_type': photoType.toDbString(),
      'photo_url': photoUrl,
      'sha256_hash': sha256Hash,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
