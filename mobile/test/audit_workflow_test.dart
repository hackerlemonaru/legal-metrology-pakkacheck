import 'package:flutter_test/flutter_test.dart';
import 'package:legal_metrology_auditor/models/product.dart';
import 'package:legal_metrology_auditor/models/audit_record.dart';
import 'package:legal_metrology_auditor/models/audit_check_result.dart';
import 'package:legal_metrology_auditor/services/mock_scan_engine.dart';
import 'package:legal_metrology_auditor/services/supabase_service.dart';

void main() {
  group('MockScanEngine & Scenario Execution Tests', () {
    final product = Product.demoTataSalt();

    test('Scenario A (PASS): Produces COMPLIANT verdict with 16 sections', () async {
      final engine = MockScanEngine();
      final scanResult = await engine.processImageSequence(
        photoPaths: ['photo_back.jpg', 'photo_front.jpg'],
        product: product,
        simulateViolation: false,
      );
      final record = await engine.compileAuditRecord(
        scanResult: scanResult,
        product: product,
        taskId: 'test-task-001',
        inspectorId: 'demo-inspector-001',
        createdFrom: AuditOrigin.assignedTask,
        photoPaths: ['photo_back.jpg', 'photo_front.jpg'],
      );

      expect(record.overallVerdict, AuditVerdict.compliant);
      expect(record.failedChecksCount, 0);
      expect(record.passedChecksCount, greaterThan(10));
      expect(record.checkResults.length, greaterThanOrEqualTo(16));
      expect(record.photos.length, greaterThanOrEqualTo(2));
      expect(record.coinRingRatio, 0.66);
    });

    test('Scenario B (FAIL): Produces NON-COMPLIANT verdict with violations', () async {
      final engine = MockScanEngine();
      final scanResult = await engine.processImageSequence(
        photoPaths: ['photo_back.jpg', 'photo_front.jpg'],
        product: product,
        simulateViolation: true,
      );
      final record = await engine.compileAuditRecord(
        scanResult: scanResult,
        product: product,
        taskId: null,
        inspectorId: 'demo-inspector-001',
        createdFrom: AuditOrigin.unscheduledCheck,
        photoPaths: ['photo_back.jpg', 'photo_front.jpg'],
      );

      expect(record.overallVerdict, AuditVerdict.nonCompliant);
      expect(record.failedChecksCount, greaterThan(0));
      expect(record.createdFrom, AuditOrigin.unscheduledCheck);
      
      final violations = record.checkResults.where((r) => r.isViolation || r.status == LegalCheckStatus.fail).toList();
      expect(violations, isNotEmpty);
      expect(violations.any((v) => v.ruleReference.contains('Rule 7')), true);
    });

    test('Multi-photo dynamic addition support (Min 2 required, + additions)', () async {
      final engine = MockScanEngine();
      final scanResult = await engine.processImageSequence(
        photoPaths: ['photo_back.jpg', 'photo_front.jpg', 'side_panel.jpg', 'scale_display.jpg'],
        product: product,
        simulateViolation: false,
      );
      final record = await engine.compileAuditRecord(
        scanResult: scanResult,
        product: product,
        taskId: null,
        inspectorId: 'demo-inspector-001',
        createdFrom: AuditOrigin.unscheduledCheck,
        photoPaths: ['photo_back.jpg', 'photo_front.jpg', 'side_panel.jpg', 'scale_display.jpg'],
      );

      expect(record.photos.length, greaterThanOrEqualTo(2));
    });
  });

  group('Supabase Offline & Immutability Vault Tests', () {
    test('Lock and persist audit saves to immutable history and clears from drafts', () async {
      final service = SupabaseService();
      final product = Product.demoTataSalt();
      final engine = MockScanEngine();

      final scanResult = await engine.processImageSequence(
        photoPaths: ['photo1.jpg', 'photo2.jpg'],
        product: product,
      );
      final record = await engine.compileAuditRecord(
        scanResult: scanResult,
        product: product,
        taskId: 'task-101',
        inspectorId: 'demo-inspector-001',
        createdFrom: AuditOrigin.assignedTask,
        photoPaths: ['photo1.jpg', 'photo2.jpg'],
      );

      // Save as draft first
      await service.saveDraft(record);
      final draftsBefore = await service.fetchSavedDrafts();
      expect(draftsBefore.any((d) => d.id == record.id), true);

      // Lock evidence
      final locked = record.copyWith(
        status: AuditStatus.locked,
        evidenceLockedAt: DateTime.now(),
        photoFrontSha256: 'hash_front_abc',
        photoBackSha256: 'hash_back_def',
      );
      await service.lockAndPersistAudit(locked);

      // Drafts should now be empty and history should contain the locked record
      final draftsAfter = await service.fetchSavedDrafts();
      expect(draftsAfter.any((d) => d.id == record.id), false);

      final history = await service.fetchAuditHistory();
      expect(history.any((h) => h.id == record.id && h.status == AuditStatus.locked), true);
    });
  });
}
