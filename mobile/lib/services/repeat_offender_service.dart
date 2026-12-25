import '../models/audit_record.dart';
import '../core/law/rules_engine.dart';

enum RecidivismRiskLevel {
  clean,
  watchlist,
  highRiskRepeatOffender;

  String get displayLabel {
    switch (this) {
      case RecidivismRiskLevel.clean:
        return 'CLEAN COMPLIANCE';
      case RecidivismRiskLevel.watchlist:
        return 'WATCHLIST (PRIOR CONTRAVENTION)';
      case RecidivismRiskLevel.highRiskRepeatOffender:
        return 'HIGH RISK REPEAT OFFENDER';
    }
  }
}

/// Aggregated Recidivism Intelligence Dossier
class RepeatOffenderDossier {
  final String entityName; // Manufacturer, Packer, or Seller
  final String entityType; // 'MANUFACTURER', 'SELLER', 'BRAND'
  final String jurisdiction;
  final int totalAudits;
  final int violationCount;
  final int cleanCount;
  final DateTime lastAuditDate;
  final DateTime? lastViolationDate;
  final RecidivismRiskLevel riskLevel;
  final String recommendedCompoundingBand;
  final List<String> flaggedViolations;

  const RepeatOffenderDossier({
    required this.entityName,
    required this.entityType,
    required this.jurisdiction,
    required this.totalAudits,
    required this.violationCount,
    required this.cleanCount,
    required this.lastAuditDate,
    this.lastViolationDate,
    required this.riskLevel,
    required this.recommendedCompoundingBand,
    required this.flaggedViolations,
  });

  double get violationRate => totalAudits > 0 ? (violationCount / totalAudits) : 0.0;
}

/// Service aggregating recidivism metrics from immutable audit logs
class RepeatOffenderService {
  static final RepeatOffenderService _instance = RepeatOffenderService._internal();
  factory RepeatOffenderService() => _instance;
  RepeatOffenderService._internal();

  /// Aggregates historical audits into an entity dossier
  RepeatOffenderDossier buildEntityDossier({
    required String entityName,
    required List<AuditRecord> historicalAudits,
    String entityType = 'MANUFACTURER',
    String jurisdiction = 'Delhi NCR',
  }) {
    final entityAudits = historicalAudits.where((a) {
      return a.productName.toLowerCase().contains(entityName.toLowerCase()) ||
          a.genericName.toLowerCase().contains(entityName.toLowerCase()) ||
          a.gtin.contains(entityName);
    }).toList();

    if (entityAudits.isEmpty) {
      return RepeatOffenderDossier(
        entityName: entityName,
        entityType: entityType,
        jurisdiction: jurisdiction,
        totalAudits: 0,
        violationCount: 0,
        cleanCount: 0,
        lastAuditDate: DateTime.now(),
        riskLevel: RecidivismRiskLevel.clean,
        recommendedCompoundingBand: '₹0 (No Prior Contraventions)',
        flaggedViolations: const [],
      );
    }

    final totalAudits = entityAudits.length;
    final nonCompliantAudits = entityAudits.where((a) => a.overallVerdict == AuditVerdict.nonCompliant).toList();
    final violationCount = nonCompliantAudits.length;
    final cleanCount = totalAudits - violationCount;

    final flagged = <String>[];
    for (final audit in nonCompliantAudits) {
      for (final check in audit.checkResults) {
        if (check.isViolation && !flagged.contains(check.ruleReference)) {
          flagged.add('${check.ruleReference}: ${check.checkName}');
        }
      }
    }

    RecidivismRiskLevel risk;
    if (violationCount == 0) {
      risk = RecidivismRiskLevel.clean;
    } else if (violationCount == 1) {
      risk = RecidivismRiskLevel.watchlist;
    } else {
      risk = RecidivismRiskLevel.highRiskRepeatOffender;
    }

    final compounding = LegalRulesEngine.estimateCompoundingBand(
      violationCount: violationCount,
      hasQuantityViolation: flagged.any((f) => f.contains('Rule 11') || f.contains('First Schedule')),
      repeatOffenceCount: violationCount > 1 ? (violationCount - 1) : 0,
    );

    return RepeatOffenderDossier(
      entityName: entityName,
      entityType: entityType,
      jurisdiction: jurisdiction,
      totalAudits: totalAudits,
      violationCount: violationCount,
      cleanCount: cleanCount,
      lastAuditDate: entityAudits.first.createdAt,
      lastViolationDate: nonCompliantAudits.isNotEmpty ? nonCompliantAudits.first.createdAt : null,
      riskLevel: risk,
      recommendedCompoundingBand: compounding,
      flaggedViolations: flagged,
    );
  }
}
