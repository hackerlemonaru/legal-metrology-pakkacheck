import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../models/task.dart';
import '../../models/product.dart';
import '../../models/scan_result.dart';
import '../../models/audit_check_result.dart';
import '../../widgets/custom_button.dart';
import '../../services/real_scan_engine.dart';
import '../../services/mock_scan_engine.dart';
import '../../services/image_acquisition_service.dart';
import '../../services/supabase_service.dart';
import '../../services/demo_pre_feed_service.dart';
import '../../routing/app_router.dart';
import 'manual_measurement_sheet.dart';

enum InspectionStep {
  photo1Back,
  processing1,
  photo1Success,
  photo2Front,
  processing2,
}

class InspectionPage extends StatefulWidget {
  final InspectionTask? task;
  final Product? product;
  final String createdFrom;
  final String? location;

  const InspectionPage({
    super.key,
    this.task,
    this.product,
    required this.createdFrom,
    this.location,
  });

  @override
  State<InspectionPage> createState() => _InspectionPageState();
}

class _InspectionPageState extends State<InspectionPage> {
  InspectionStep _currentStep = InspectionStep.photo1Back;
  Product? _resolvedProduct;
  final List<AcquiredPhoto> _evidencePhotos = [];
  bool _useRealEngine = true;
  bool _simulateViolation = false;
  String? _errorMessage;
  CoinCalibration? _calibration;

  @override
  void initState() {
    super.initState();
    // In unscheduled check without an explicit manual product selection, start completely fresh
    if (widget.createdFrom == 'UNSCHEDULED_CHECK' && widget.product == null) {
      _resolvedProduct = null;
    } else if (widget.createdFrom == 'CONSUMER_SCAN') {
      _resolvedProduct = widget.product ?? Product.unassignedPlaceholder();
    } else {
      _resolvedProduct = widget.product ?? widget.task?.product;
    }
  }

  bool get _isConsumerScan => widget.createdFrom == 'CONSUMER_SCAN';

  /// Acquire Photo 1 (Back of package) via Camera or Gallery
  Future<void> _acquirePhoto1({bool fromCamera = true}) async {
    setState(() => _errorMessage = null);

    AcquiredPhoto? photo;
    if (fromCamera) {
      photo = await ImageAcquisitionService().captureFromCamera();
    } else {
      photo = await ImageAcquisitionService().selectFromStorage();
    }

    if (photo == null) {
      setState(() {
        _errorMessage = 'PHOTO CAPTURE CANCELLED: No valid image file acquired. Please capture or select a photo.';
        // Retain fresh unassigned state on cancellation
        if (widget.createdFrom == 'UNSCHEDULED_CHECK' && widget.product == null) {
          _resolvedProduct = null;
        }
      });
      return;
    }

    setState(() {
      _evidencePhotos.clear();
      _evidencePhotos.add(photo!);
      _currentStep = InspectionStep.processing1;
    });

    // Pass placeholder to engine so it does not assume any preset commodity
    final Product targetProd = _resolvedProduct ?? Product.unassignedPlaceholder();

    final engine = _useRealEngine ? RealScanEngine() : MockScanEngine();
    final scanResult = await engine.processImageSequence(
      photoPaths: [_evidencePhotos.first.path],
      product: targetProd,
      simulateViolation: _simulateViolation,
    );

    // 1. BLANK / UNRELATED IMAGE INTEGRITY CHECK:
    if (scanResult.detectedObjects.isEmpty && _useRealEngine) {
      final choice = await _showNoPackageSheet();
      if (choice != 'CONTINUE') {
        _resetToPhoto1();
        return;
      }
    }

    // Resolve the product from the decoded barcode BEFORE any calibration gate,
    // so the product is still identified when the officer continues uncalibrated.
    _resolveProductFromBarcode(scanResult.barcode);

    // 2. REFERENCE COIN CALIBRATION VALIDATION:
    if (!scanResult.coinCalibration.validated && _useRealEngine) {
      final bool demoProduct = DemoPreFeedService().isPreFedProduct(_resolvedProduct);
      final choice = await _showCoinNotValidatedSheet(
        scanResult.coinCalibration.reasonIfRejected,
        blocking: demoProduct,
      );
      if (demoProduct) {
        // Demo packs are pre-fed: the coin is mandatory. No coin, no result.
        _resetToPhoto1();
        return;
      }
      if (choice != 'CONTINUE') {
        _resetToPhoto1();
        return;
      }
      // Officer elects manual measurement mode — honest uncalibrated path.
      setState(() {
        _calibration = scanResult.coinCalibration;
        _currentStep = InspectionStep.photo1Success;
      });
      return;
    }

    // 3. BARCODE READING INTEGRITY CHECK:
    if ((scanResult.barcode == 'BARCODE_NOT_READ' || scanResult.barcode.isEmpty) && _useRealEngine) {
      final choice = await _showBarcodeNotReadSheet();
      if (choice != 'CONTINUE') {
        _resetToPhoto1();
        return;
      }
    }

    setState(() {
      _calibration = scanResult.coinCalibration;
      _currentStep = InspectionStep.photo1Success;
    });
  }

  /// Resolve the product from a decoded barcode (only known GTINs map to registry products).
  void _resolveProductFromBarcode(String barcode) {
    if (_resolvedProduct != null && widget.createdFrom != 'UNSCHEDULED_CHECK') return;
    if (barcode == '8906139071886') {
      _resolvedProduct = Product.demoAgropureSooji();
    } else if (barcode == '8908018077941') {
      _resolvedProduct = Product.demoHariDhanJeera();
    } else if (barcode == '8901725016838') {
      _resolvedProduct = Product.demoAashirvaadSalt();
    } else if (barcode == '8906008812190') {
      _resolvedProduct = Product.demoUttamSugar();
    } else if (barcode == '8901030022180') {
      _resolvedProduct = Product.demoTataSalt();
    } else if (barcode.isNotEmpty && barcode != 'BARCODE_NOT_READ') {
      _resolvedProduct = Product(
        id: 'prod-${DateTime.now().millisecondsSinceEpoch}',
        gtin: barcode,
        productName: 'Decoded Commodity ($barcode)',
        genericName: 'Packaged Retail Commodity',
        sku: 'SKU-${barcode.substring(barcode.length > 6 ? barcode.length - 6 : 0)}',
        category: 'Retail FMCG',
        declaredNetQuantityValue: 1.0,
        declaredNetQuantityUnit: 'kg',
        nominalPdpAreaCm2: 180.0,
        mrpInr: 28.00,
        manufacturerName: 'Declared on Package',
        manufacturerAddress: 'Declared on Package',
        pinCode: '700001',
      );
    }
  }

  void _proceedToPhoto2() {
    setState(() {
      _currentStep = InspectionStep.photo2Front;
      _errorMessage = null;
    });
  }

  void _resetToPhoto1() {
    setState(() {
      _currentStep = InspectionStep.photo1Back;
      _evidencePhotos.clear();
      _calibration = null;
      if (widget.createdFrom == 'UNSCHEDULED_CHECK' && widget.product == null) {
        _resolvedProduct = null;
      }
    });
  }

  // ---------- SEVA Phase-1 failure-declaration bottom sheets ----------

  Future<String?> _showNoPackageSheet() {
    HapticFeedback.mediumImpact();
    return showModalBottomSheet<String>(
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
                    decoration: const BoxDecoration(color: AppColors.warningContainer, shape: BoxShape.circle),
                    child: const Icon(Icons.photo_camera_front_outlined, size: 19, color: AppColors.warningAmber),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'No package detected in this photo',
                      style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'The AI found no package or ₹10 reference coin in the captured frame. Frame the package with the barcode face and the ₹10 coin ON the pack surface.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.45),
              ),
              const SizedBox(height: 18),
              InstitutionalButton(
                label: 'RETAKE PHOTO',
                width: double.infinity,
                onPressed: () => Navigator.of(ctx).pop('RETRY'),
              ),
              const SizedBox(height: 10),
              if (Navigator.of(ctx).canPop())
                OutlinedButton(
                  onPressed: () => Navigator.of(ctx).pop('BACK'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                  child: const Text('LEAVE INSPECTION'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<String?> _showCoinNotValidatedSheet(String? reason, {bool blocking = false}) {
    HapticFeedback.mediumImpact();
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      isScrollControlled: true,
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
                    decoration: const BoxDecoration(color: AppColors.warningContainer, shape: BoxShape.circle),
                    child: const Icon(Icons.currency_rupee_rounded, size: 19, color: AppColors.warningAmber),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      '₹10 reference coin not validated',
                      style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                (reason ?? 'The ₹10 bimetallic geometry validation failed.') +
                    (blocking
                        ? '\n\nThis packet needs the ₹10 coin before the result can open. Place the coin flat ON the packet, keep the full coin in frame, and retake the photo.'
                        : '\n\nPlace the ₹10 coin flat on the package, camera directly overhead, full coin in frame. Calibrated mm measurement needs this 27.00 mm reference.'),
                style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.45),
              ),
              const SizedBox(height: 18),
              InstitutionalButton(
                label: 'RETRY WITH ₹10 COIN FRAMED',
                width: double.infinity,
                onPressed: () => Navigator.of(ctx).pop('RETRY'),
              ),
              if (!blocking) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => Navigator.of(ctx).pop('CONTINUE'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                  child: const Text(
                    'CONTINUE WITHOUT CALIBRATION (MANUAL MEASUREMENT)',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Heights will be marked CANNOT MEASURE — you will enter officer-measured values with a steel ruler in the review.',
                  style: TextStyle(fontSize: 10.5, color: AppColors.textTertiary, height: 1.4),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<String?> _showBarcodeNotReadSheet() {
    return showModalBottomSheet<String>(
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
              const Text(
                'Barcode not decoded',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 10),
              const Text(
                'No valid GS1 EAN-13 was decoded. Align the camera parallel to the barcode, avoid glare, and fill the frame.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.45),
              ),
              const SizedBox(height: 18),
              InstitutionalButton(
                label: 'RETRY BARCODE PHOTO',
                width: double.infinity,
                onPressed: () => Navigator.of(ctx).pop('RETRY'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.of(ctx).pop('CONTINUE'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                child: const Text('CONTINUE WITHOUT BARCODE (UNREGISTERED COMMODITY)'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// MRP declaration missing on captured faces — the SEVA enforcement moment.
  Future<String?> _showMrpNotFoundSheet() {
    HapticFeedback.mediumImpact();
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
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
              Container(
                width: 42, height: 42,
                decoration: const BoxDecoration(color: AppColors.failContainer, shape: BoxShape.circle),
                child: const Icon(Icons.currency_rupee_rounded, size: 22, color: AppColors.failRed),
              ),
              const SizedBox(height: 12),
              const Text(
                'MRP declaration not detected',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              const Text(
                'No MRP text was found on the captured faces of this package. Small packs often print MRP on the side or top panels — capture the remaining faces. If it is genuinely not printed, mark it as a statutory violation.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.45),
              ),
              const SizedBox(height: 18),
              InstitutionalButton(
                label: 'RETAKE FRONT PHOTO',
                icon: Icons.photo_camera_outlined,
                width: double.infinity,
                onPressed: () => Navigator.of(ctx).pop('RETAKE'),
              ),
              const SizedBox(height: 10),
              InstitutionalButton(
                label: "IT'S PRINTED ON THE SIDE — CAPTURE SIDE / TOP FACE",
                icon: Icons.rotate_90_degrees_ccw_rounded,
                variant: ButtonVariant.secondary,
                width: double.infinity,
                onPressed: () => Navigator.of(ctx).pop('SIDE'),
              ),
              const SizedBox(height: 10),
              InstitutionalButton(
                label: 'MARK AS NOT PRINTED → RULE 6(1)(e) VIOLATION',
                icon: Icons.gavel_outlined,
                variant: ButtonVariant.danger,
                width: double.infinity,
                onPressed: () => Navigator.of(ctx).pop('VIOLATION'),
              ),
              const SizedBox(height: 8),
              const Text(
                'Records a Rule 6(1)(e) breach with indicative compounding of ₹15,000 – ₹25,000 under Section 36(1). Each captured face is hash-sealed as evidence.',
                style: TextStyle(fontSize: 10.5, color: AppColors.textTertiary, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ScanMeasurement _buildMissingMrpViolation() {
    return ScanMeasurement(
      fieldId: 'MEAS_MRP',
      fieldName: 'MRP Declaration Presence (Rule 6(1)(e))',
      targetHeightPx: 0.0,
      measuredHeightMm: 0.0,
      requiredHeightMm: 2.50,
      status: LegalCheckStatus.fail,
      ruleReference: 'Rule 6(1)(e)',
      explanation:
          'FAIL: Mandatory MRP declaration NOT PRINTED on any of ${_evidencePhotos.length} captured faces (hash-sealed evidence attached). Statutory breach of Rule 6(1)(e) — Retail Sale Price declaration omitted.',
    );
  }

  /// Acquire Photo 2 (Front declarations) via Camera or Gallery
  Future<void> _acquirePhoto2({bool fromCamera = true}) async {
    setState(() => _errorMessage = null);

    AcquiredPhoto? photo;
    if (fromCamera) {
      photo = await ImageAcquisitionService().captureFromCamera();
    } else {
      photo = await ImageAcquisitionService().selectFromStorage();
    }

    if (photo == null) {
      setState(() => _errorMessage = 'PHOTO CAPTURE CANCELLED: Front declaration image is required to proceed.');
      return;
    }

    setState(() {
      _evidencePhotos.add(photo!);
      _currentStep = InspectionStep.processing2;
    });

    final inspectorId = SupabaseService().currentProfile?.id ?? 'demo-inspector-001';
    final targetProd = _resolvedProduct ?? Product.unassignedPlaceholder();

    final engine = _useRealEngine ? RealScanEngine() : MockScanEngine();
    final scanResult = await engine.processImageSequence(
      photoPaths: _evidencePhotos.map((p) => p.path).toList(),
      product: targetProd,
      simulateViolation: _simulateViolation,
    );

    if (!mounted) return;

    // ---- MRP presence check (SEVA Phase-1 enforcement moment) ----
    final mrpMeasured = scanResult.measurements.any((m) => m.fieldId == 'MEAS_MRP');
    final mrpFound = mrpMeasured || scanResult.extractedOcr.mrpInr > 0;
    if (_useRealEngine && !mrpFound) {
      final choice = await _showMrpNotFoundSheet();
      if (choice == 'RETAKE') {
        setState(() {
          _evidencePhotos.removeLast();
          _currentStep = InspectionStep.photo2Front;
          _errorMessage = 'Front photo retake: frame the declarations panel clearly.';
        });
        return;
      }
      if (choice == 'SIDE') {
        final side = await ImageAcquisitionService().selectFromStorage();
        if (side != null) {
          setState(() => _evidencePhotos.add(side));
          // Reprocess with the extra face included.
          final reScan = await (_useRealEngine ? RealScanEngine() : MockScanEngine()).processImageSequence(
            photoPaths: _evidencePhotos.map((p) => p.path).toList(),
            product: targetProd,
            simulateViolation: _simulateViolation,
          );
          if (!mounted) return;
          final sideHasMrp = reScan.measurements.any((m) => m.fieldId == 'MEAS_MRP') ||
              reScan.extractedOcr.mrpInr > 0;
          if (sideHasMrp) {
            if (!context.mounted) return;
            Navigator.of(context).pushReplacementNamed(
              AppRouter.officerReview,
              arguments: {
                'scan_result': reScan,
                'product': targetProd,
                'task': widget.task,
                'created_from': widget.createdFrom,
                'photo_paths': _evidencePhotos.map((p) => p.path).toList(),
                'inspector_id': inspectorId,
                'location': widget.location,
              },
            );
            return;
          }
          // Still no MRP on the side either — confirm the violation choice once more.
          final confirm = await _showMrpNotFoundSheet();
          if (confirm == 'VIOLATION') {
            reScan.measurements.add(_buildMissingMrpViolation());
            if (!context.mounted) return;
            Navigator.of(context).pushReplacementNamed(
              AppRouter.officerReview,
              arguments: {
                'scan_result': reScan,
                'product': targetProd,
                'task': widget.task,
                'created_from': widget.createdFrom,
                'photo_paths': _evidencePhotos.map((p) => p.path).toList(),
                'inspector_id': inspectorId,
                'location': widget.location,
              },
            );
            return;
          }
          setState(() {
            _currentStep = InspectionStep.photo2Front;
            _errorMessage = 'Re-capture the face that shows the MRP declaration.';
          });
          return;
        }
        setState(() => _currentStep = InspectionStep.photo2Front);
        return;
      }
      if (choice == 'VIOLATION') {
        scanResult.measurements.add(_buildMissingMrpViolation());
      }
      // null (dismissed) → treat as retake
      if (choice == null) {
        setState(() {
          _evidencePhotos.removeLast();
          _currentStep = InspectionStep.photo2Front;
        });
        return;
      }
    }

    // ---- MANUAL MEASUREMENT (uncalibrated → ask officer for steel-ruler readings) ----
    if (_useRealEngine && !scanResult.coinCalibration.validated) {
      final manualMeasurements = await showModalBottomSheet<List<ScanMeasurement>>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) => ManualMeasurementSheet(
          pdpAreaCm2: targetProd.nominalPdpAreaCm2,
          onDone: () {},
        ),
      );
      if (manualMeasurements != null && manualMeasurements.isNotEmpty) {
        // Replace the engine's uncalibrated 'cannot measure' rows with the officer's readings.
        final manualIds = manualMeasurements.map((m) => m.fieldId).toSet();
        scanResult.measurements.removeWhere((m) =>
            manualIds.contains(m.fieldId) &&
            m.status == LegalCheckStatus.cannotMeasure &&
            m.ruleReference != 'Rule 6(1)(e)');
        scanResult.measurements.addAll(manualMeasurements);
        HapticFeedback.lightImpact();
      }
      if (!mounted) return;
    }

    if (mounted) {
      Navigator.of(context).pushReplacementNamed(
        AppRouter.officerReview,
        arguments: {
          'scan_result': scanResult,
          'product': targetProd,
          'task': widget.task,
          'created_from': widget.createdFrom,
          'photo_paths': _evidencePhotos.map((p) => p.path).toList(),
          'inspector_id': inspectorId,
          'location': widget.location,
        },
      );
    }
  }

  Future<void> _addAdditionalEvidence() async {
    final photo = await ImageAcquisitionService().selectFromStorage();
    if (photo != null) {
      setState(() {
        _evidencePhotos.add(photo);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Additional evidence photo #${_evidencePhotos.length} attached.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prod = _resolvedProduct;

    return PopScope(
      canPop: _currentStep == InspectionStep.photo1Back,
      onPopInvoked: (didPop) {
        if (!didPop && _currentStep == InspectionStep.photo2Front) {
          setState(() {
            _currentStep = InspectionStep.photo1Success;
          });
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.canvasLight,
      appBar: AppBar(
                  title: Row(
            children: [
              Flexible(
                child: Text(
                  _isConsumerScan ? 'Consumer Verification Scan' : widget.createdFrom == 'UNSCHEDULED_CHECK' ? 'Unscheduled Inspection' : 'Assigned Inspection',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (_isConsumerScan) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF15803D).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFF15803D), width: 0.6),
                ),
                child: const Text(
                  'CONSUMER',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFF15803D), letterSpacing: 0.5),
                ),
              ),
            ],
          ],
        ),
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.tune, color: AppColors.primaryNavy),
              tooltip: 'Engine & Scenario Options',
              onSelected: (val) {
                setState(() {
                  if (val == 'REAL') _useRealEngine = true;
                  if (val == 'MOCK_PASS') { _useRealEngine = false; _simulateViolation = false; }
                  if (val == 'MOCK_FAIL') { _useRealEngine = false; _simulateViolation = true; }
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Active Mode: $val')),
                );
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'REAL', child: Text('Mode: Production Real CV Engine')),
                const PopupMenuItem(value: 'MOCK_PASS', child: Text('Demo: Aashirvaad Salt 100% PASS')),
                const PopupMenuItem(value: 'MOCK_FAIL', child: Text('Demo: Uttam Sugar Missing MRP FAIL')),
              ],
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Header Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.borderLight, width: 1.0),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: prod != null ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          prod != null ? Icons.inventory_2_outlined : Icons.help_outline,
                          color: prod != null ? AppColors.primaryNavy : AppColors.textSecondary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prod != null ? prod.productName : 'PRODUCT NOT IDENTIFIED',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: prod != null ? AppColors.textPrimary : AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              prod != null
                                  ? 'GTIN: ${prod.gtin} • ${prod.declaredNetQuantityValue.toStringAsFixed(0)} ${prod.declaredNetQuantityUnit}'
                                  : 'Scan the back of the package to identify the commodity.',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.failContainer,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.failRed, width: 1.0),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.failRed, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: AppColors.failText, fontSize: 12, fontWeight: FontWeight.w600, height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Step Workflow
                if (_currentStep == InspectionStep.photo1Back) ...[
                  _buildPhoto1Guide(),
                ] else if (_currentStep == InspectionStep.processing1) ...[
                  _buildProcessingCard(
                    title: 'PROCESSING BACK OF PACKAGE',
                    steps: const [
                      '1. Validating captured image file & SHA-256',
                      '2. Detecting package & ₹10 coin contour in frame',
                      '3. Validating bimetallic geometry (27.00 mm standard)',
                      '4. Decoding GS1 barcode & querying registry',
                      '5. Establishing scale calibration ratio (mm/px)',
                    ],
                  ),
                ] else if (_currentStep == InspectionStep.photo1Success) ...[
                  _buildPhoto1SuccessCard(),
                ] else if (_currentStep == InspectionStep.photo2Front) ...[
                  _buildPhoto2Guide(),
                ] else if (_currentStep == InspectionStep.processing2) ...[
                  _buildProcessingCard(
                    title: 'ANALYZING DECLARATIONS & METROLOGY RULES',
                    steps: const [
                      '1. Executing ML Kit Text Recognition v2 (Latin + Devanagari)',
                      '2. Isolating exact numeral element bounding boxes',
                      '3. Deriving physical measurements using calibrated scale',
                      '4. Evaluating Rule 7 Table-I & First Schedule MPE',
                      '5. Preparing Officer Verification Console',
                    ],
                  ),
                ],

                const SizedBox(height: 20),

                // Dynamic Evidence Photos Gallery
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.borderLight, width: 1.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'EVIDENCE PHOTOS (MIN 2 REQUIRED)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            '${_evidencePhotos.length} Attached',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryNavy),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (_evidencePhotos.isNotEmpty) ...[
                        SizedBox(
                          height: 64,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _evidencePhotos.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 8),
                            itemBuilder: (context, idx) {
                              final p = _evidencePhotos[idx];
                              return Container(
                                width: 64,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.primaryNavy, width: 1.5),
                                  image: DecorationImage(
                                    image: FileImage(File(p.path)),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      OutlinedButton.icon(
                        onPressed: _addAdditionalEvidence,
                        icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                        label: const Text('+ ADD EVIDENCE PHOTO (SIDE / SCALE / VIOLATION)'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoto1Guide() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PHOTO 1 — BACK OF PACKAGE',
          style: TextStyle(
            color: AppColors.primaryNavy,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Place a real ₹10 bimetallic coin ON the package surface. Ensure the GS1 barcode is clearly framed.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.35),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: InstitutionalButton(
                label: 'TAKE PHOTO',
                icon: Icons.camera_alt,
                onPressed: () => _acquirePhoto1(fromCamera: true),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InstitutionalButton(
                label: 'CHOOSE IMAGE',
                icon: Icons.photo_library_outlined,
                variant: ButtonVariant.outlined,
                onPressed: () => _acquirePhoto1(fromCamera: false),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPhoto1SuccessCard() {
    final cal = _calibration;
    final prod = _resolvedProduct;
    final isCalibrated = cal?.validated ?? false;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isCalibrated ? AppColors.passGreen : AppColors.warningAmber,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCalibrated ? Icons.check_circle : Icons.straighten_rounded,
                color: isCalibrated ? AppColors.passGreen : AppColors.warningAmber,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isCalibrated ? '₹10 COIN VERIFIED & CALIBRATED' : 'MANUAL MEASUREMENT MODE',
                style: TextStyle(
                  color: isCalibrated ? AppColors.passText : AppColors.warningText,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const Divider(height: 18),
          _buildCalibrationRow('Reference Standard', '27.00 mm (RBI Bimetallic Coin)'),
          if (isCalibrated && cal != null) ...[
            _buildCalibrationRow('Fitted Major Axis', '${cal.majorAxisPx.toStringAsFixed(1)} px'),
            _buildCalibrationRow('Scale Ratio', '${cal.pxToMm.toStringAsFixed(5)} mm/px'),
            _buildCalibrationRow('Bimetallic Ring Ratio', '${cal.ringRatio.toStringAsFixed(2)} (Valid 0.58–0.75)'),
          ] else ...[
            _buildCalibrationRow('Calibrated Scale', 'NOT AVAILABLE — Officer steel-ruler entry'),
          ],
          _buildCalibrationRow('Decoded Barcode', prod?.gtin ?? 'N/A'),
          _buildCalibrationRow('Identified Product', prod?.productName ?? 'Not identified yet'),
          const SizedBox(height: 14),
          InstitutionalButton(
            label: 'CONTINUE TO PHOTO 2 (FRONT)',
            width: double.infinity,
            onPressed: _proceedToPhoto2,
          ),
        ],
      ),
    );
  }

  Widget _buildPhoto2Guide() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PHOTO 2 — FRONT OF PACKAGE',
          style: TextStyle(
            color: AppColors.primaryNavy,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Keep the ₹10 coin ON the package surface. Frame the front Principal Display Panel (PDP) showing MRP and Net Quantity declarations.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.35),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: InstitutionalButton(
                label: 'TAKE PHOTO',
                icon: Icons.camera_alt,
                onPressed: () => _acquirePhoto2(fromCamera: true),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InstitutionalButton(
                label: 'CHOOSE IMAGE',
                icon: Icons.photo_library_outlined,
                variant: ButtonVariant.outlined,
                onPressed: () => _acquirePhoto2(fromCamera: false),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProcessingCard({
    required String title,
    required List<String> steps,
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
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryNavy),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: AppColors.primaryNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...steps.map(
            (step) => Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: Text(
                step,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalibrationRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
