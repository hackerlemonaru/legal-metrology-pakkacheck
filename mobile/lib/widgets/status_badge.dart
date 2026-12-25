import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/audit_check_result.dart';
import '../models/audit_record.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color? borderColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.borderColor,
    this.icon,
  });

  factory StatusBadge.fromCheckStatus(LegalCheckStatus status) {
    switch (status) {
      case LegalCheckStatus.pass:
        return const StatusBadge(
          label: 'PASS',
          backgroundColor: AppColors.passContainer,
          textColor: AppColors.passText,
          borderColor: AppColors.passGreen,
          icon: Icons.check_circle_outline,
        );
      case LegalCheckStatus.fail:
        return const StatusBadge(
          label: 'FAIL',
          backgroundColor: AppColors.failContainer,
          textColor: AppColors.failText,
          borderColor: AppColors.failRed,
          icon: Icons.highlight_off,
        );
      case LegalCheckStatus.warning:
        return const StatusBadge(
          label: 'WARNING',
          backgroundColor: AppColors.warningContainer,
          textColor: AppColors.warningText,
          borderColor: AppColors.warningAmber,
          icon: Icons.warning_amber_rounded,
        );
      case LegalCheckStatus.reviewRequired:
        return const StatusBadge(
          label: 'REVIEW',
          backgroundColor: AppColors.warningContainer,
          textColor: AppColors.warningText,
          borderColor: AppColors.warningAmber,
          icon: Icons.rule,
        );
      case LegalCheckStatus.undetected:
        return const StatusBadge(
          label: 'UNDETECTED',
          backgroundColor: AppColors.warningContainer,
          textColor: AppColors.warningText,
          borderColor: AppColors.warningAmber,
          icon: Icons.help_outline,
        );
      case LegalCheckStatus.notApplicable:
        return const StatusBadge(
          label: 'N/A',
          backgroundColor: AppColors.neutralContainer,
          textColor: AppColors.neutralText,
          borderColor: AppColors.neutralGrey,
        );
      case LegalCheckStatus.notMeasured:
      case LegalCheckStatus.cannotMeasure:
        return const StatusBadge(
          label: 'CANNOT MEASURE',
          backgroundColor: AppColors.neutralContainer,
          textColor: AppColors.neutralText,
          borderColor: AppColors.neutralGrey,
        );
    }
  }

  factory StatusBadge.fromVerdict(AuditVerdict verdict) {
    switch (verdict) {
      case AuditVerdict.compliant:
        return const StatusBadge(
          label: 'COMPLIANT',
          backgroundColor: AppColors.passContainer,
          textColor: AppColors.passText,
          borderColor: AppColors.passGreen,
          icon: Icons.verified_outlined,
        );
      case AuditVerdict.nonCompliant:
        return const StatusBadge(
          label: 'NON-COMPLIANT',
          backgroundColor: AppColors.failContainer,
          textColor: AppColors.failText,
          borderColor: AppColors.failRed,
          icon: Icons.gavel,
        );
      case AuditVerdict.reviewRequired:
        return const StatusBadge(
          label: 'REVIEW REQUIRED',
          backgroundColor: AppColors.warningContainer,
          textColor: AppColors.warningText,
          borderColor: AppColors.warningAmber,
          icon: Icons.error_outline,
        );
      case AuditVerdict.cannotMeasure:
        return const StatusBadge(
          label: 'CANNOT MEASURE',
          backgroundColor: AppColors.neutralContainer,
          textColor: AppColors.neutralText,
          borderColor: AppColors.neutralGrey,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: borderColor ?? backgroundColor,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
