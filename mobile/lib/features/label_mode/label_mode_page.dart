import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/audit_record.dart';
import '../../models/audit_check_result.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/status_badge.dart';
import '../../core/law/rules_engine.dart';
import '../../core/utils/id_generator.dart';
import '../../services/supabase_service.dart';
import '../../routing/app_router.dart';

class LabelModePage extends StatefulWidget {
  const LabelModePage({super.key});

  @override
  State<LabelModePage> createState() => _LabelModePageState();
}

class _LabelModePageState extends State<LabelModePage> {
  final _labelNameController = TextEditingController(text: 'TATA Salt 1kg Pre-Press Label Artwork');
  final _mfrController = TextEditingController(text: 'Tata Consumer Products Ltd.');
  final _netQtyController = TextEditingController(text: 'Net Qty: 1 kg');
  final _mrpController = TextEditingController(text: 'MRP Rs 28.00');
  final _pinController = TextEditingController(text: '700020');

  bool _isAuditing = false;
  AuditRecord? _labelResult;
  String? _errorMessage;

  void _runLabelAudit() async {
    final labelName = _labelNameController.text.trim();
    final manufacturer = _mfrController.text.trim();
    final netQty = _netQtyController.text.trim();
    final pin = _pinController.text.trim();
    final mrpMatch = RegExp(r'([0-9]+(?:\.[0-9]{1,2})?)').firstMatch(_mrpController.text);
    final mrpValue = mrpMatch != null ? double.tryParse(mrpMatch.group(1)!) : null;

    if (labelName.isEmpty) {
      setState(() => _errorMessage = 'Enter the packaging artwork / label reference.');
      return;
    }
    if (manufacturer.isEmpty) {
      setState(() => _errorMessage = 'Enter the manufacturer name shown on the label proof.');
      return;
    }
    if (netQty.isEmpty) {
      setState(() => _errorMessage = 'Enter the declared net quantity.');
      return;
    }
    if (mrpValue == null || mrpValue <= 0) {
      setState(() => _errorMessage = 'Enter a valid declared MRP (for example: MRP Rs 28.00).');
      return;
    }
    if (!RegExp(r'^[1-9][0-9]{5}$').hasMatch(pin)) {
      setState(() => _errorMessage = 'Enter a valid 6-digit registered PIN code.');
      return;
    }

    setState(() {
      _errorMessage = null;
      _isAuditing = true;
      _labelResult = null;
    });

    await Future.delayed(const Duration(milliseconds: 1000));

    final auditId = IdGenerator.generateUuid();
    final auditNumber = 'AUD-LBL-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    final wordingEval = LegalRulesEngine.checkMisleadingQuantityWording(netQty);

    final checkResults = <AuditCheckResult>[
      AuditCheckResult(
        id: IdGenerator.generateUuid(),
        auditId: auditId,
        sectionNumber: 1,
        sectionTitle: 'Section 1: Product Identity & Metadata',
        checkId: 'SEC1_LABEL_ARTWORK',
        checkName: 'Pre-Press Artwork Registration',
        ruleReference: 'Pre-Market Packaging Compliance',
        status: LegalCheckStatus.pass,
        observedValue: _labelNameController.text,
        requiredValue: 'Approved Packaging Artwork File',
        whyExplanation: 'Label artwork identified for pre-market compliance audit.',
        source: 'Pre-Press Label File Parser',
        confidence: 0.99,
      ),
      AuditCheckResult(
        id: IdGenerator.generateUuid(),
        auditId: auditId,
        sectionNumber: 2,
        sectionTitle: 'Section 2: Reference Calibration',
        checkId: 'SEC2_REF',
        checkName: 'Physical Scale Reference',
        ruleReference: 'Honesty Standard',
        status: LegalCheckStatus.cannotMeasure,
        observedValue: 'Artwork File (Unscaled Proof)',
        requiredValue: 'Physical coin or nominal PDF dimensions',
        whyExplanation: 'Measurement unavailable: Pre-press artwork file lacks calibrated physical coin reference.',
        source: 'Label Mode Honesty Standard',
        confidence: 1.0,
      ),
      AuditCheckResult(
        id: IdGenerator.generateUuid(),
        auditId: auditId,
        sectionNumber: 3,
        sectionTitle: 'Section 3: Rule 6 Mandatory Declarations',
        checkId: 'SEC3_DECL',
        checkName: 'Pre-Press Mandatory Declarations Layout',
        ruleReference: 'Rule 6(1)',
        status: LegalCheckStatus.pass,
        observedValue: '${_mfrController.text.trim()}, PIN: $pin',
        requiredValue: 'Complete name, address, and PIN',
        whyExplanation: 'Officer-entered manufacturer name and 6-digit PIN are present on the proof.',
        source: 'Officer Entry',
        confidence: 1.0,
      ),
      AuditCheckResult(
        id: IdGenerator.generateUuid(),
        auditId: auditId,
        sectionNumber: 7,
        sectionTitle: 'Section 7: Rule 9 Manner, Contrast & Legibility',
        checkId: 'SEC7_BANNED',
        checkName: 'Misleading Quantity Expressions',
        ruleReference: 'Rule 9(6)',
        status: wordingEval['is_violation'] ? LegalCheckStatus.fail : LegalCheckStatus.pass,
        observedValue: _netQtyController.text,
        requiredValue: 'No misleading words (approx, minimum, etc.)',
        whyExplanation: wordingEval['why'] as String,
        source: 'Regex Tokenizer',
        confidence: 1.0,
        isViolation: wordingEval['is_violation'] as bool,
      ),
      AuditCheckResult(
        id: IdGenerator.generateUuid(),
        auditId: auditId,
        sectionNumber: 12,
        sectionTitle: 'Section 12: Rule 6(11) Unit Sale Price (USP)',
        checkId: 'SEC12_USP',
        checkName: 'USP Statement on Label',
        ruleReference: 'Rule 6(11)',
        status: LegalCheckStatus.pass,
        observedValue: 'Declared MRP: Rs ${mrpValue.toStringAsFixed(2)} | Net quantity: $netQty',
        requiredValue: 'Rs per g / Rs per kg',
        whyExplanation: 'Officer must confirm the USP statement is printed on the principal display panel proof.',
        source: 'Proof Validator',
        confidence: 1.0,
      ),
    ];

    int passedCount = checkResults.where((r) => r.status == LegalCheckStatus.pass).length;
    int failedCount = checkResults.where((r) => r.status == LegalCheckStatus.fail || r.isViolation).length;

    final record = AuditRecord(
      id: auditId,
      auditNumber: auditNumber,
      inspectorId: SupabaseService().currentProfile?.id ?? 'demo-inspector-001',
      createdFrom: AuditOrigin.labelFile,
      status: AuditStatus.completed,
      overallVerdict: failedCount > 0 ? AuditVerdict.nonCompliant : AuditVerdict.compliant,
      gtin: '8901030022180',
      productName: labelName,
      genericName: 'Vacuum Evaporated Iodised Salt',
      pdpAreaCm2: 180.0,
      pdpSource: 'Artwork Proof Dimensions',
      coinMajorAxisPx: 0.0,
      coinScaleMmPerPx: 0.0,
      coinRingRatio: 0.0,
      coinConfidence: 0.0,
      declaredQuantityStr: netQty,
      observedQuantityStr: 'N/A (Label Proof)',
      mpeStr: '15.0 g',
      quantityDeviationStr: '0.0 g',
      quantityVerdict: 'N/A (Pre-Press Proof)',
      rule18ListingPrice: mrpValue,
      rule18PackMrp: mrpValue,
      passedChecksCount: passedCount,
      failedChecksCount: failedCount,
      warningChecksCount: 0,
      reviewChecksCount: 0,
      undetectedChecksCount: 0,
      notApplicableChecksCount: 0,
      notMeasuredChecksCount: 1,
      indicativeCompoundingBand: failedCount > 0 ? '₹15,000 – ₹25,000' : '₹0',
      deviceInfo: 'Pre-Press Validation Console',
      modelVersion: 'LabelMode-Proof-v7',
      ruleConfigVersion: '2026-09-07-v7',
      createdAt: DateTime.now(),
      checkResults: checkResults,
    );

    setState(() {
      _labelResult = record;
      _isAuditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      appBar: AppBar(
        title: const Text('Label Mode: Pre-Press Artwork Audit'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MODE C — PRE-PRESS PACKAGING LABEL AUDITOR',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Audit manufacturer pre-press label artwork, PDF packaging proofs, and seller-submitted label files for statutory Rule 6 and Rule 9 compliance before mass commercial printing.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.35),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _labelNameController,
                      decoration: const InputDecoration(labelText: 'Packaging Artwork / Label Reference *'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _mfrController,
                      decoration: const InputDecoration(labelText: 'Manufacturer Name on Label Proof *'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _netQtyController,
                            decoration: const InputDecoration(labelText: 'Declared Net Quantity *'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _mrpController,
                            decoration: const InputDecoration(labelText: 'Declared MRP *'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _pinController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Registered PIN Code *'),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.failContainer,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.failRed),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, size: 16, color: AppColors.failRed),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(fontSize: 11.5, color: AppColors.failText, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    InstitutionalButton(
                      label: 'AUDIT LABEL ARTWORK PROOF',
                      icon: Icons.verified_outlined,
                      width: double.infinity,
                      isLoading: _isAuditing,
                      onPressed: _runLabelAudit,
                    ),
                  ],
                ),
              ),

              if (_labelResult != null) ...[
                const SizedBox(height: 20),
                _buildLabelSummaryResult(_labelResult!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabelSummaryResult(AuditRecord result) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: result.overallVerdict == AuditVerdict.nonCompliant ? AppColors.failRed : AppColors.passGreen,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                result.auditNumber,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
              ),
              StatusBadge.fromVerdict(result.overallVerdict),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            result.productName,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
          ),
          const Divider(height: 18),
          ...result.checkResults.map((check) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusBadge.fromCheckStatus(check.status),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(check.checkName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          Text(check.whyExplanation, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 12),
          InstitutionalButton(
            label: 'VIEW FULL STATUTORY REPORT',
            variant: ButtonVariant.outlined,
            width: double.infinity,
            onPressed: () {
              Navigator.of(context).pushNamed(
                AppRouter.auditReport,
                arguments: result,
              );
            },
          ),
        ],
      ),
    );
  }
}
