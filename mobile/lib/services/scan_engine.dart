import '../models/audit_record.dart';
import '../models/product.dart';
import '../models/scan_result.dart';

abstract class ScanEngine {
  /// Process raw camera image frames through CV/OCR/Calibration pipeline
  Future<ScanResult> processImageSequence({
    required List<String> photoPaths,
    required Product product,
    bool simulateViolation = false,
  });

  /// Compile structured ScanResult into a legally complete 16-section AuditRecord
  Future<AuditRecord> compileAuditRecord({
    required ScanResult scanResult,
    required Product product,
    required String? taskId,
    required String inspectorId,
    required AuditOrigin createdFrom,
    required List<String> photoPaths,
    String? retailerAddress,
  });
}
