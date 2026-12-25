import 'package:flutter_test/flutter_test.dart';
import 'package:legal_metrology_auditor/models/profile.dart';
import 'package:legal_metrology_auditor/models/product.dart';
import 'package:legal_metrology_auditor/models/task.dart';
import 'package:legal_metrology_auditor/models/audit_record.dart';

void main() {
  group('RBAC & Role Serialization Tests', () {
    test('UserRole converts to correct DB strings', () {
      expect(UserRole.controller.toDbString(), 'CONTROLLER');
      expect(UserRole.assistantController.toDbString(), 'ASSISTANT_CONTROLLER');
      expect(UserRole.inspector.toDbString(), 'INSPECTOR');
    });

    test('UserRole parses from DB strings correctly', () {
      expect(UserRole.fromString('CONTROLLER'), UserRole.controller);
      expect(UserRole.fromString('ASSISTANT_CONTROLLER'), UserRole.assistantController);
      expect(UserRole.fromString('INSPECTOR'), UserRole.inspector);
      expect(UserRole.fromString('UNKNOWN'), UserRole.inspector); // Default fallback
    });

    test('UserProfile parses and creates JSON', () {
      final profile = UserProfile.demoInspector();
      final json = profile.toJson();
      expect(json['role'], 'INSPECTOR');
      expect(json['full_name'], 'Inspector R. K. Sharma');
    });
  });

  group('Product & Task Model Tests', () {
    test('Demo Tata Salt product is valid and populated', () {
      final product = Product.demoTataSalt();
      expect(product.gtin, '8901030022180');
      expect(product.productName, 'TATA SALT');
      expect(product.nominalPdpAreaCm2, 180.0);
      expect(product.declaredNetQuantityValue, 1.0);
      expect(product.declaredNetQuantityUnit, 'kg');
    });

    test('Demo Task matches single seed requirement', () {
      final task = InspectionTask.demoTask();
      expect(task.taskNumber, 'TASK-2026-DEL-SALT01');
      expect(task.product?.productName, 'AASHIRVAAD IODIZED SALT');
      expect(task.priority, TaskPriority.routine);
      expect(task.status, TaskStatus.pending);
    });
  });

  group('AuditRecord State & Immutability Tests', () {
    test('AuditRecord lock state update is valid', () {
      final audit = AuditRecord(
        id: 'test-audit-1',
        auditNumber: 'AUD-2026-001',
        inspectorId: 'demo-inspector-1',
        createdFrom: AuditOrigin.assignedTask,
        status: AuditStatus.completed,
        overallVerdict: AuditVerdict.compliant,
        gtin: '8901030022180',
        productName: 'TATA SALT',
        genericName: 'Vacuum Evaporated Salt',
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
        warningChecksCount: 1,
        reviewChecksCount: 0,
        undetectedChecksCount: 0,
        notApplicableChecksCount: 1,
        notMeasuredChecksCount: 0,
        indicativeCompoundingBand: '₹0',
        deviceInfo: 'Android 15',
        modelVersion: 'yolo11n-rdd-v1-fp16',
        ruleConfigVersion: '2026-09-07-v7',
        createdAt: DateTime.now(),
      );

      expect(audit.status, AuditStatus.completed);

      final lockedAudit = audit.copyWith(
        status: AuditStatus.locked,
        evidenceLockedAt: DateTime.now(),
        photoFrontSha256: 'hash_front_123',
        photoBackSha256: 'hash_back_456',
      );

      expect(lockedAudit.status, AuditStatus.locked);
      expect(lockedAudit.evidenceLockedAt, isNotNull);
      expect(lockedAudit.photoFrontSha256, 'hash_front_123');
    });
  });
}
