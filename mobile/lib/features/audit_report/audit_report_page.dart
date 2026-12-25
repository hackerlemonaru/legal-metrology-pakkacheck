import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:crypto/crypto.dart';
import '../../theme/app_colors.dart';
import '../../models/audit_record.dart';
import '../../models/audit_check_result.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/custom_button.dart';
import '../../services/supabase_service.dart';
import '../../routing/app_router.dart';

class AuditReportPage extends StatefulWidget {
  final AuditRecord auditRecord;

  const AuditReportPage({
    super.key,
    required this.auditRecord,
  });

  @override
  State<AuditReportPage> createState() => _AuditReportPageState();
}

class _AuditReportPageState extends State<AuditReportPage> {
  late AuditRecord _record;
  bool _isLocked = false;
  bool _isLocking = false;

  @override
  void initState() {
    super.initState();
    _record = widget.auditRecord;
    _isLocked = _record.status == AuditStatus.locked;
  }

  void _handleLockEvidence() async {
    HapticFeedback.mediumImpact();
    setState(() => _isLocking = true);

    // Compute real SHA-256 hashes from evidence photos (not fake constants)
    String frontHash = _record.photoFrontSha256 ?? 'unknown';
    String backHash = _record.photoBackSha256 ?? 'unknown';
    try {
      if (_record.photos.isNotEmpty) {
        final backFile = File(_record.photos.first.photoUrl);
        if (backFile.existsSync()) {
          backHash = sha256.convert(backFile.readAsBytesSync()).toString();
        }
      }
      if (_record.photos.length > 1) {
        final frontFile = File(_record.photos[1].photoUrl);
        if (frontFile.existsSync()) {
          frontHash = sha256.convert(frontFile.readAsBytesSync()).toString();
        }
      }
    } catch (_) {}

    final updatedRecord = _record.copyWith(
      status: AuditStatus.locked,
      evidenceLockedAt: DateTime.now(),
      photoFrontSha256: frontHash,
      photoBackSha256: backHash,
    );

    setState(() {
      _record = updatedRecord;
      _isLocked = true;
      _isLocking = false;
    });

    // Persist (with 15s timeout for VPS sync)
    await SupabaseService().lockAndPersistAudit(updatedRecord);

    if (mounted) {
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.lock_rounded, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Audit ${updatedRecord.auditNumber} locked & synced to control room.',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.primaryNavy,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  void _handleRedoScan() {
    if (_isLocked) {
      // If locked, return to unscheduled check / home to prevent overwriting
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Locked audit preserved. Starting fresh inspection session.'),
        ),
      );
      Navigator.of(context).pushReplacementNamed(AppRouter.unscheduledCheck);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final violations = _record.checkResults.where((r) => r.isViolation || r.status == LegalCheckStatus.fail).toList();

    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      appBar: AppBar(
        title: const Text('Statutory Audit Report'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =======================================================
              // 1. OVERALL AUDIT
              // =======================================================
              _buildOverallAuditCard(),
              const SizedBox(height: 20),

              // =======================================================
              // 2. AUDIT VIOLATIONS
              // =======================================================
              _buildViolationsSection(violations),
              const SizedBox(height: 24),

              // =======================================================
              // 3. DETAILED AUDIT (ALL 16 SECTIONS)
              // =======================================================
              const Text(
                'DETAILED AUDIT (16 STATUTORY SECTIONS)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: AppColors.primaryNavy,
                ),
              ),
              const SizedBox(height: 12),
              _buildDetailedAuditSections(),
              const SizedBox(height: 24),

              // Evidence Lock Stamp (If Locked)
              if (_isLocked) ...[
                _buildLockedEvidenceBanner(),
                const SizedBox(height: 24),
              ],

              // Bottom Actions: RE-DO SCAN and LOCK EVIDENCE
              Row(
                children: [
                  Expanded(
                    child: InstitutionalButton(
                      label: 'RE-DO SCAN',
                      variant: ButtonVariant.outlined,
                      icon: Icons.refresh_outlined,
                      onPressed: _handleRedoScan,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InstitutionalButton(
                      label: _isLocked ? 'EVIDENCE LOCKED' : (_isLocking ? 'LOCKING...' : 'LOCK EVIDENCE'),
                      variant: _isLocked ? ButtonVariant.secondary : ButtonVariant.primary,
                      icon: _isLocked ? Icons.lock : Icons.lock_outline,
                      onPressed: (_isLocked || _isLocking) ? null : _handleLockEvidence,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverallAuditCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'OVERALL AUDIT',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                _record.auditNumber,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  _record.productName,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge.fromVerdict(_record.overallVerdict),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${_record.genericName} • ${_record.createdFrom.displayLabel}',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const Divider(height: 24),

          // Counts Grid
          const Text(
            'COMPLIANCE SUMMARY COUNTS',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildCountItem('Passed', _record.passedChecksCount, AppColors.passGreen),
              _buildCountItem('Failed', _record.failedChecksCount, AppColors.failRed),
              _buildCountItem('Warnings', _record.warningChecksCount, AppColors.warningAmber),
              _buildCountItem('Review', _record.reviewChecksCount, AppColors.borderlineBlue),
              _buildCountItem('N/A', _record.notApplicableChecksCount, AppColors.neutralGrey),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCountItem(String label, int count, Color color) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildViolationsSection(List<AuditCheckResult> violations) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: violations.isNotEmpty ? const Color(0xFFFEF2F2) : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: violations.isNotEmpty ? AppColors.failRed.withOpacity(0.5) : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                violations.isNotEmpty ? Icons.gavel : Icons.check_circle_outline,
                color: violations.isNotEmpty ? AppColors.failRed : AppColors.passGreen,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'AUDIT VIOLATIONS (${violations.length})',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: violations.isNotEmpty ? AppColors.failRed : AppColors.passText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (violations.isEmpty)
            const Text(
              'No statutory violations detected. All declarations comply with the Legal Metrology (Packaged Commodities) Rules, 2011.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.35),
            )
          else
            ...violations.map(
              (v) => Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.failRed.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            v.ruleReference,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.failRed),
                          ),
                          StatusBadge.fromCheckStatus(v.status),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(v.checkName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text('Observed: ${v.observedValue ?? "Deficient"}', style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)),
                      Text('Required: ${v.requiredValue ?? "Statutory Standard"}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(v.whyExplanation, style: const TextStyle(fontSize: 11, color: AppColors.failText, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailedAuditSections() {
    // Group results by section
    final Map<String, List<AuditCheckResult>> sectionMap = {};
    for (final res in _record.checkResults) {
      sectionMap.putIfAbsent(res.sectionTitle, () => []).add(res);
    }

    return Column(
      children: sectionMap.entries.map((entry) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: ExpansionTile(
            initiallyExpanded: entry.value.any((r) => r.isViolation || r.status == LegalCheckStatus.warning),
            shape: const Border(),
            title: Text(
              entry.key,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryNavy,
              ),
            ),
            childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: entry.value.map((item) => _buildCheckResultRow(item)).toList(),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCheckResultRow(AuditCheckResult item) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.borderLight, width: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item.checkName,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
              StatusBadge.fromCheckStatus(item.status),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 2,
            children: [
              Text(
                'Rule: ${item.ruleReference}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaryNavy),
              ),
              if (item.source != null)
                Text(
                  item.source!,
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
            ],
          ),
          const SizedBox(height: 4),
          if (item.observedValue != null)
            Text(
              'Observed: ${item.observedValue}',
              style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
            ),
          if (item.requiredValue != null)
            Text(
              'Required: ${item.requiredValue}',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          const SizedBox(height: 4),
          Text(
            item.whyExplanation,
            style: TextStyle(
              fontSize: 11,
              fontStyle: FontStyle.italic,
              color: item.status == LegalCheckStatus.fail ? AppColors.failText : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLockedEvidenceBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.passGreen),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lock, color: AppColors.passGreen, size: 18),
              SizedBox(width: 8),
              Text(
                'EVIDENCE PERMANENTLY LOCKED',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: AppColors.passText,
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          _buildLockRow('Audit ID', _record.id),
          _buildLockRow('Locked At', _formatLockTime(_record.evidenceLockedAt)),
          _buildLockRow('Geotag Fix', _formatGeotag(_record)),
          _buildLockRow('Device Signature', _record.deviceInfo),
          _buildLockRow('Photo Front SHA-256', _record.photoFrontSha256 ?? 'Not available'),
          _buildLockRow('Photo Back SHA-256', _record.photoBackSha256 ?? 'Not available'),
          _buildLockRow('CV Model Pipeline', _record.modelVersion),
          _buildLockRow('Law Config Version', _record.ruleConfigVersion),
        ],
      ),
    );
  }

  String _formatLockTime(DateTime? time) {
    if (time == null) return 'Not recorded';
    final local = time.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(local.day)}/${two(local.month)}/${local.year} ${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
  }

  String _formatGeotag(AuditRecord record) {
    if (record.lat == null || record.lon == null) return 'GPS NOT AVAILABLE';
    final accuracy = record.locationAccuracy != null
        ? ' (±${record.locationAccuracy!.toStringAsFixed(1)} m)'
        : '';
    return '${record.lat!.toStringAsFixed(5)}, ${record.lon!.toStringAsFixed(5)}$accuracy';
  }

  Widget _buildLockRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
