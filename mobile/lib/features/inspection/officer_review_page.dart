import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../models/scan_result.dart';
import '../../models/product.dart';
import '../../models/task.dart';
import '../../models/audit_record.dart';
import '../../widgets/custom_button.dart';
import '../../services/scan_engine.dart';
import '../../services/real_scan_engine.dart';
import '../../services/mock_scan_engine.dart';
import '../../services/location_service.dart';
import '../../routing/app_router.dart';

class OfficerReviewPage extends StatefulWidget {
  final ScanResult scanResult;
  final Product product;
  final InspectionTask? task;
  final String createdFrom;
  final List<String> photoPaths;
  final String inspectorId;
  final String? location;

  const OfficerReviewPage({
    super.key,
    required this.scanResult,
    required this.product,
    this.task,
    required this.createdFrom,
    required this.photoPaths,
    required this.inspectorId,
    this.location,
  });

  @override
  State<OfficerReviewPage> createState() => _OfficerReviewPageState();
}

class _OfficerReviewPageState extends State<OfficerReviewPage> {
  late ExtractedOcrData _editedOcr;
  bool _isCompiling = false;

  late TextEditingController _observedWeightController;
  late TextEditingController _mrpController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _mfrNameController;
  late TextEditingController _mfrPinController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _expiryController;

  @override
  void initState() {
    super.initState();
    _editedOcr = widget.scanResult.extractedOcr.clone();

    _observedWeightController = TextEditingController(
      text: _editedOcr.observedQuantityGrams > 0 ? _editedOcr.observedQuantityGrams.toStringAsFixed(1) : '',
    );
    _mrpController = TextEditingController(
      text: _editedOcr.mrpInr > 0 ? _editedOcr.mrpInr.toStringAsFixed(2) : '',
    );
    _sellingPriceController = TextEditingController(
      text: _editedOcr.sellingPriceInr > 0 ? _editedOcr.sellingPriceInr.toStringAsFixed(2) : '',
    );
    _mfrNameController = TextEditingController(text: _editedOcr.manufacturerName);
    _mfrPinController = TextEditingController(text: _editedOcr.pinCode);
    _phoneController = TextEditingController(text: _editedOcr.phone ?? '');
    _emailController = TextEditingController(text: _editedOcr.email ?? '');
    _expiryController = TextEditingController(text: _editedOcr.expiryDate);
  }

  @override
  void dispose() {
    _observedWeightController.dispose();
    _mrpController.dispose();
    _sellingPriceController.dispose();
    _mfrNameController.dispose();
    _mfrPinController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  void _generateAuditReport() async {
    // Apply officer edits first (so validation checks the entered values)
    _editedOcr.observedQuantityGrams = double.tryParse(_observedWeightController.text) ?? _editedOcr.observedQuantityGrams;
    _editedOcr.mrpInr = double.tryParse(_mrpController.text) ?? _editedOcr.mrpInr;
    _editedOcr.sellingPriceInr = double.tryParse(_sellingPriceController.text) ?? _editedOcr.sellingPriceInr;
    _editedOcr.manufacturerName = _mfrNameController.text.trim();
    _editedOcr.pinCode = _mfrPinController.text.trim();
    _editedOcr.phone = _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null;
    _editedOcr.email = _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null;
    _editedOcr.expiryDate = _expiryController.text.trim();
    _editedOcr.isOfficerEdited = true;

    // ---- MANDATORY FIELD VALIDATION (SEVA: prevents empty report) ----
    final List<String> missing = [];
    if (_editedOcr.observedQuantityGrams <= 0) {
      missing.add('Officer-Observed Net Weight (from calibrated scale) is REQUIRED.');
    }
    if (_editedOcr.sellingPriceInr <= 0) {
      missing.add('Store Retail Selling / Invoice Price is REQUIRED for Rule 18(2) price discipline check.');
    }
    if (_editedOcr.manufacturerName.isEmpty) {
      missing.add('Manufacturer name is REQUIRED (Rule 6(1)(a)).');
    }
    if (!RegExp(r'^[1-9][0-9]{5}$').hasMatch(_editedOcr.pinCode)) {
      missing.add('Registered 6-digit PIN code is REQUIRED (Rule 6(1)(a)).');
    }
    if (missing.isNotEmpty) {
      HapticFeedback.heavyImpact();
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38, height: 38,
                      decoration: const BoxDecoration(color: AppColors.failContainer, shape: BoxShape.circle),
                      child: const Icon(Icons.block_rounded, size: 19, color: AppColors.failRed),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Statutory report cannot be generated',
                        style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ...missing.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.arrow_right_rounded, size: 16, color: AppColors.failRed),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(m, style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4)),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 14),
                const Text(
                  'Fill these mandatory fields above, then generate the statutory report.',
                  style: TextStyle(fontSize: 11, color: AppColors.textTertiary),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('UNDERSTOOD — FILL REQUIRED FIELDS'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return;
    }

    setState(() => _isCompiling = true);

    final updatedScanResult = ScanResult(
      imageQuality: widget.scanResult.imageQuality,
      detectedObjects: widget.scanResult.detectedObjects,
      coinCalibration: widget.scanResult.coinCalibration,
      extractedOcr: _editedOcr,
      barcode: widget.scanResult.barcode,
      measurements: widget.scanResult.measurements,
      isMock: widget.scanResult.isMock,
      modelVersion: widget.scanResult.modelVersion,
      timestamp: widget.scanResult.timestamp,
      executionTimeMs: widget.scanResult.executionTimeMs,
      errorMessage: widget.scanResult.errorMessage,
    );

    final origin = widget.createdFrom == 'UNSCHEDULED_CHECK'
        ? AuditOrigin.unscheduledCheck
        : widget.createdFrom == 'CONSUMER_SCAN'
            ? AuditOrigin.consumerScan
            : AuditOrigin.assignedTask;

    // Match the engine to the scan source: demo mock scans compile with the mock engine.
    final ScanEngine engine = widget.scanResult.isMock ? MockScanEngine() : RealScanEngine();
    try {
      if (LocationService().lastKnownFix == null) {
        await LocationService().acquireRealLocationFix();
      }
      final auditRecord = await engine.compileAuditRecord(
        scanResult: updatedScanResult,
        product: widget.product,
        taskId: widget.task?.id,
        inspectorId: widget.inspectorId,
        createdFrom: origin,
        photoPaths: widget.photoPaths,
        retailerAddress: widget.location,
      );

      if (mounted) {
        Navigator.of(context).pushReplacementNamed(
          AppRouter.auditReport,
          arguments: auditRecord,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isCompiling = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not generate the report: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      appBar: AppBar(
        title: const Text('Officer Verification & Review'),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'AI / OCR EXTRACTION REVIEW',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.warningContainer,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'OFFICER OVERSIGHT',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.warningText),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Verify extracted declarations and input calibrated scale weight. AI extraction is advisory; officer correction takes statutory precedence.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.35),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Calibration Summary Banner
              _buildCalibrationSummary(),

              const SizedBox(height: 16),

              // Section: Physical Quantity Weight Entry
              _buildSectionCard(
                title: '1. STATUTORY NET QUANTITY VERIFICATION',
                subtitle: 'Entered from physical calibrated scale. Never measured by camera.',
                children: [
                  _buildReviewField(
                    label: 'Declared Net Quantity (From Package OCR)',
                    detectedValue: _editedOcr.declaredQuantityStr,
                    confidence: 0.98,
                    controller: null, // Read-only from package
                    readOnly: true,
                  ),
                  const SizedBox(height: 10),
                  _buildReviewField(
                    label: 'Officer-Observed Net Weight (Grams) *',
                    detectedValue: 'Calibrated Scale Reading',
                    confidence: 1.0,
                    controller: _observedWeightController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    suffixText: 'g',
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Section: Price Discipline
              _buildSectionCard(
                title: '2. RULE 18 PRICE DISCIPLINE',
                subtitle: 'Declared retail price vs actual store selling price.',
                children: [
                  _buildReviewField(
                    label: 'Package Declared MRP (INR) *',
                    detectedValue: '₹${widget.product.mrpInr.toStringAsFixed(2)}',
                    confidence: 0.96,
                    controller: _mrpController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    prefixText: '₹ ',
                  ),
                  const SizedBox(height: 10),
                  _buildReviewField(
                    label: 'Store Retail Selling / Invoice Price (INR) *',
                    detectedValue: 'Field Shelf Price',
                    confidence: 1.0,
                    controller: _sellingPriceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    prefixText: '₹ ',
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Section: Mandatory Declarations
              _buildSectionCard(
                title: '3. RULE 6 MANDATORY DECLARATIONS',
                subtitle: 'Manufacturer, Consumer Care, and Postal Details.',
                children: [
                  _buildReviewField(
                    label: 'Manufacturer Name *',
                    detectedValue: _editedOcr.manufacturerName,
                    confidence: 0.95,
                    controller: _mfrNameController,
                  ),
                  const SizedBox(height: 10),
                  _buildReviewField(
                    label: 'Registered PIN Code *',
                    detectedValue: _editedOcr.pinCode,
                    confidence: 0.97,
                    controller: _mfrPinController,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 10),
                  _buildReviewField(
                    label: 'Consumer Care Helpline Phone *',
                    detectedValue: _editedOcr.phone ?? 'Not Found',
                    confidence: 0.93,
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 10),
                  _buildReviewField(
                    label: 'Consumer Care Email (Optional per Rule 6(2))',
                    detectedValue: _editedOcr.email ?? 'Missing (Triggering WARN)',
                    confidence: 0.88,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 10),
                  _buildReviewField(
                    label: 'Expiry / Best Before Statement',
                    detectedValue: _editedOcr.expiryDate,
                    confidence: 0.94,
                    controller: _expiryController,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Primary Action
              InstitutionalButton(
                label: 'GENERATE STATUTORY AUDIT REPORT',
                icon: Icons.assignment_turned_in_outlined,
                width: double.infinity,
                isLoading: _isCompiling,
                onPressed: _generateAuditReport,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalibrationSummary() {
    final calib = widget.scanResult.coinCalibration;
    final validated = calib.validated;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: validated ? AppColors.passGreen : AppColors.warningAmber),
      ),
      child: Row(
        children: [
          Icon(
            validated ? Icons.check_circle_outline : Icons.straighten_rounded,
            color: validated ? AppColors.passGreen : AppColors.warningAmber,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  validated ? '₹10 REFERENCE CALIBRATION LOCKED' : 'MANUAL MEASUREMENT MODE (NO COIN REFERENCE)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: validated ? AppColors.passText : AppColors.warningText,
                    letterSpacing: 0.4,
                  ),
                ),
                Text(
                  validated
                      ? '27.00 mm Standard • Scale: ${calib.pxToMm.toStringAsFixed(4)} mm/px • Ring Ratio: ${calib.ringRatio}'
                      : 'Physical mm scale unavailable. Heights stay CANNOT MEASURE unless officer steel-ruler readings were entered.',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: AppColors.primaryNavy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const Divider(height: 18),
          ...children,
        ],
      ),
    );
  }

  Widget _buildReviewField({
    required String label,
    required String detectedValue,
    required double confidence,
    required TextEditingController? controller,
    bool readOnly = false,
    TextInputType? keyboardType,
    String? prefixText,
    String? suffixText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
            ),
            Text(
              'Conf: ${(confidence * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: confidence >= 0.90 ? AppColors.passGreen : AppColors.warningAmber,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (readOnly)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariantLight,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Text(
              detectedValue,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
          )
        else
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: 1,
            textInputAction: TextInputAction.next,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              isDense: true,
              prefixText: prefixText,
              suffixText: suffixText,
              helperText: 'Detected: $detectedValue',
              helperStyle: const TextStyle(fontSize: 11, color: AppColors.textTertiary),
              helperMaxLines: 3,
              errorMaxLines: 3,
            ),
          ),
      ],
    );
  }
}
