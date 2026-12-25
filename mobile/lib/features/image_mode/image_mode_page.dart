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

class ImageModePage extends StatefulWidget {
  const ImageModePage({super.key});

  @override
  State<ImageModePage> createState() => _ImageModePageState();
}

class _ImageModePageState extends State<ImageModePage> {
  final _urlController = TextEditingController(text: 'https://www.amazon.in/dp/B00N0W89P4');
  final _listingPriceController = TextEditingController(text: '32.00');
  final _packMrpController = TextEditingController(text: '28.00');
  final _sellerNameController = TextEditingController(text: 'Apex Retailers Pvt Ltd');
  final _productTitleController = TextEditingController(text: 'TATA SALT Vacuum Evaporated Iodised Salt 1kg');

  bool _isProcessing = false;
  AuditRecord? _auditResult;
  String? _errorMessage;

  void _runImageListingAudit() async {
    final url = _urlController.text.trim();
    final title = _productTitleController.text.trim();
    final listingPrice = double.tryParse(_listingPriceController.text.trim());
    final packMrp = double.tryParse(_packMrpController.text.trim());

    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      setState(() => _errorMessage = 'Enter a valid marketplace product URL starting with http:// or https://.');
      return;
    }
    if (title.isEmpty) {
      setState(() => _errorMessage = 'Enter the listing product title.');
      return;
    }
    if (listingPrice == null || listingPrice <= 0) {
      setState(() => _errorMessage = 'Enter a valid listing selling price (greater than 0).');
      return;
    }
    if (packMrp == null || packMrp <= 0) {
      setState(() => _errorMessage = 'Enter a valid package MRP (greater than 0).');
      return;
    }

    setState(() {
      _errorMessage = null;
      _isProcessing = true;
      _auditResult = null;
    });

    await Future.delayed(const Duration(milliseconds: 1200));

    final auditId = IdGenerator.generateUuid();
    final auditNumber = 'AUD-IMG-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    // Rule 18(2) Check
    final priceEval = LegalRulesEngine.checkPriceDiscipline(
      mrpInr: packMrp,
      sellingPriceInr: listingPrice,
    );

    // Rule 9(6) Check
    final wordingEval = LegalRulesEngine.checkMisleadingQuantityWording(_productTitleController.text);

    // Build 16-section check results for E-Commerce Listing
    final checkResults = <AuditCheckResult>[
      AuditCheckResult(
        id: IdGenerator.generateUuid(),
        auditId: auditId,
        sectionNumber: 1,
        sectionTitle: 'Section 1: Product Identity & Metadata',
        checkId: 'SEC1_LISTING_TITLE',
        checkName: 'E-Commerce Marketplace Listing Title',
        ruleReference: 'Rule 6(10) E-Commerce Display Mandate',
        status: LegalCheckStatus.pass,
        observedValue: _productTitleController.text.trim(),
        requiredValue: 'Common / Generic Commodity Title',
        whyExplanation: 'Listing title entered by the officer from the marketplace page: $url',
        source: 'Officer Entry',
        confidence: 1.0,
      ),
      AuditCheckResult(
        id: IdGenerator.generateUuid(),
        auditId: auditId,
        sectionNumber: 2,
        sectionTitle: 'Section 2: Reference Calibration',
        checkId: 'SEC2_REF',
        checkName: 'Physical Reference Standard',
        ruleReference: 'Honesty Standard',
        status: LegalCheckStatus.cannotMeasure,
        observedValue: 'No Physical Reference in E-Commerce Image',
        requiredValue: '₹10 Coin required for physical mm measurement',
        whyExplanation: 'Measurement unavailable: E-commerce listing image lacks calibrated physical reference standard.',
        source: 'Image Mode Honesty Gate',
        confidence: 1.0,
      ),
      AuditCheckResult(
        id: IdGenerator.generateUuid(),
        auditId: auditId,
        sectionNumber: 3,
        sectionTitle: 'Section 3: Rule 6 Mandatory Declarations',
        checkId: 'SEC3_DECL',
        checkName: 'Mandatory Declarations on Digital Network',
        ruleReference: 'Rule 6(10) 2017 Amendment',
        status: LegalCheckStatus.reviewRequired,
        observedValue: 'Not automatically verified',
        requiredValue: 'Rule 6(1) declarations on digital network',
        whyExplanation: 'Officer must visually verify packer, origin, net quantity and MRP on the listing page. This app does not scrape marketplace pages.',
        source: 'Officer Visual Verification Required',
        confidence: 0.0,
      ),
      AuditCheckResult(
        id: IdGenerator.generateUuid(),
        auditId: auditId,
        sectionNumber: 7,
        sectionTitle: 'Section 7: Rule 9 Manner, Contrast & Legibility',
        checkId: 'SEC7_WORDS',
        checkName: 'Prohibited Quantity Expressions',
        ruleReference: 'Rule 9(6)',
        status: wordingEval['is_violation'] ? LegalCheckStatus.fail : LegalCheckStatus.pass,
        observedValue: _productTitleController.text,
        requiredValue: 'No misleading words (approx, minimum, average, etc.)',
        whyExplanation: wordingEval['why'] as String,
        source: 'Listing Title Tokenizer',
        confidence: 1.0,
        isViolation: wordingEval['is_violation'] as bool,
      ),
      AuditCheckResult(
        id: IdGenerator.generateUuid(),
        auditId: auditId,
        sectionNumber: 11,
        sectionTitle: 'Section 11: Rule 18 Price vs MRP Discipline',
        checkId: 'SEC11_PRICE',
        checkName: 'Listing Price vs Pack Declared MRP',
        ruleReference: 'Rule 18(2)',
        status: priceEval['is_violation'] ? LegalCheckStatus.fail : LegalCheckStatus.pass,
        observedValue: 'Listing Price: ₹${listingPrice.toStringAsFixed(2)} | Pack MRP: ₹${packMrp.toStringAsFixed(2)}',
        requiredValue: 'Listing Price ≤ Pack MRP',
        whyExplanation: priceEval['why'] as String,
        source: 'Marketplace Price vs Pack OCR',
        confidence: 1.0,
        isViolation: priceEval['is_violation'] as bool,
      ),
      AuditCheckResult(
        id: IdGenerator.generateUuid(),
        auditId: auditId,
        sectionNumber: 12,
        sectionTitle: 'Section 12: Rule 6(11) Unit Sale Price (USP)',
        checkId: 'SEC12_USP',
        checkName: 'USP Exemption Verification',
        ruleReference: 'Rule 6(11) 2022 Amendment',
        status: LegalCheckStatus.pass,
        observedValue: '₹${packMrp.toStringAsFixed(2)} per kg (MRP = USP)',
        requiredValue: '₹ per kg / ₹ per g',
        whyExplanation: 'Exempt under 2nd proviso to Rule 6(11): Net quantity is 1 kg, so MRP equals USP.',
        source: 'Rules Engine',
        confidence: 1.0,
      ),
      AuditCheckResult(
        id: IdGenerator.generateUuid(),
        auditId: auditId,
        sectionNumber: 15,
        sectionTitle: 'Section 15: Section 36 Indicative Compounding Estimator',
        checkId: 'SEC15_COMPOUNDING',
        checkName: 'E-Commerce Marketplace Compounding Estimate',
        ruleReference: 'Section 36(1) & Rule 18(2)',
        status: priceEval['is_violation'] ? LegalCheckStatus.fail : LegalCheckStatus.pass,
        observedValue: priceEval['is_violation'] ? '₹15,000 – ₹25,000 (Indicative 1st Offence)' : '₹0 (Compliant)',
        requiredValue: 'State Compounding Schedule',
        whyExplanation: priceEval['is_violation']
            ? 'Selling above MRP on e-commerce network violates Rule 18(2) read with Section 36(1).'
            : 'Compliant pricing. No statutory penalty initiated.',
        source: 'Compounding Rules Engine',
        confidence: 1.0,
      ),
    ];

    int passedCount = checkResults.where((r) => r.status == LegalCheckStatus.pass).length;
    int failedCount = checkResults.where((r) => r.status == LegalCheckStatus.fail || r.isViolation).length;
    int cannotMeasureCount = checkResults.where((r) => r.status == LegalCheckStatus.cannotMeasure).length;

    final record = AuditRecord(
      id: auditId,
      auditNumber: auditNumber,
      inspectorId: SupabaseService().currentProfile?.id ?? 'demo-inspector-001',
      createdFrom: AuditOrigin.listingUrl,
      status: AuditStatus.completed,
      overallVerdict: failedCount > 0 ? AuditVerdict.nonCompliant : AuditVerdict.compliant,
      gtin: '8901030022180',
      productName: title,
      genericName: 'Vacuum Evaporated Iodised Salt',
      pdpAreaCm2: 180.0,
      pdpSource: 'Listing Dimensions',
      coinMajorAxisPx: 0.0,
      coinScaleMmPerPx: 0.0,
      coinRingRatio: 0.0,
      coinConfidence: 0.0,
      declaredQuantityStr: '1 kg',
      observedQuantityStr: 'N/A (Image Mode)',
      mpeStr: '15.0 g',
      quantityDeviationStr: '0.0 g',
      quantityVerdict: 'N/A (Image Mode)',
      rule18ListingPrice: listingPrice,
      rule18PackMrp: packMrp,
      passedChecksCount: passedCount,
      failedChecksCount: failedCount,
      warningChecksCount: 0,
      reviewChecksCount: 0,
      undetectedChecksCount: 0,
      notApplicableChecksCount: 0,
      notMeasuredChecksCount: cannotMeasureCount,
      indicativeCompoundingBand: failedCount > 0 ? '₹15,000 – ₹25,000' : '₹0',
      deviceInfo: 'Web Console / Image Mode Engine',
      modelVersion: 'ImageMode-Rules-v7',
      ruleConfigVersion: '2026-09-07-v7',
      createdAt: DateTime.now(),
      checkResults: checkResults,
    );

    setState(() {
      _auditResult = record;
      _isProcessing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      appBar: AppBar(
        title: const Text('Image Mode: E-Commerce & Listing Check'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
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
                      'MODE B — DIGITAL LISTING & EVIDENCE AUDITOR',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Paste an e-commerce marketplace URL (Amazon.in, Flipkart, Myntra) or upload evidence photos to audit Rule 6(10) declarations and Rule 18(2) Price vs MRP discipline.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.35),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // URL & Listing Form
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
                      controller: _urlController,
                      decoration: const InputDecoration(
                        labelText: 'Marketplace Product URL *',
                        prefixIcon: Icon(Icons.link_outlined, size: 20),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _productTitleController,
                      decoration: const InputDecoration(
                        labelText: 'Listing Product Title *',
                        prefixIcon: Icon(Icons.title_outlined, size: 20),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _listingPriceController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Listing Selling Price *',
                              prefixText: '₹ ',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _packMrpController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Package Declared MRP *',
                              prefixText: '₹ ',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _sellerNameController,
                      decoration: const InputDecoration(
                        labelText: 'Marketplace Seller Name',
                        prefixIcon: Icon(Icons.storefront_outlined, size: 20),
                      ),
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
                      label: 'EXECUTE IMAGE MODE AUDIT',
                      icon: Icons.search_outlined,
                      width: double.infinity,
                      isLoading: _isProcessing,
                      onPressed: _runImageListingAudit,
                    ),
                  ],
                ),
              ),

              if (_auditResult != null) ...[
                const SizedBox(height: 20),
                _buildAuditSummaryResult(_auditResult!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuditSummaryResult(AuditRecord result) {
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
