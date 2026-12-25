import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../models/scan_result.dart';
import '../../models/audit_check_result.dart';
import '../../core/law/rules_engine.dart';
import '../../widgets/motion.dart';

/// Manual Steel-Ruler Measurement Sheet (SEVA Phase-1.2)
/// Shown after Photo 2 when calibration is unavailable (manual mode).
/// Officer enters mm readings for MRP, Net Qty, and Expiry heights
/// using a calibrated steel ruler against the package.
class ManualMeasurementSheet extends StatefulWidget {
  final double pdpAreaCm2;
  final VoidCallback onDone;

  const ManualMeasurementSheet({
    super.key,
    required this.pdpAreaCm2,
    required this.onDone,
  });

  @override
  State<ManualMeasurementSheet> createState() => _ManualMeasurementSheetState();
}

class _ManualMeasurementSheetState extends State<ManualMeasurementSheet> {
  final _mrpController = TextEditingController();
  final _netQtyController = TextEditingController();
  final _expiryController = TextEditingController();
  bool _hasError = false;

  double get _requiredHeight =>
      LegalRulesEngine.getRequiredNumeralHeight(pdpAreaCm2: widget.pdpAreaCm2);

  @override
  void dispose() {
    _mrpController.dispose();
    _netQtyController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  List<ScanMeasurement> _buildMeasurements() {
    final measurements = <ScanMeasurement>[];
    final required = _requiredHeight;

    // MRP height
    final mrpMm = double.tryParse(_mrpController.text);
    if (mrpMm != null && mrpMm > 0) {
      final borderline = (mrpMm - required).abs() <= 0.30;
      measurements.add(ScanMeasurement(
        fieldId: 'MEAS_MRP',
        fieldName: 'MRP Numeral Height (Steel Ruler)',
        targetHeightPx: 0.0,
        measuredHeightMm: mrpMm,
        requiredHeightMm: required,
        status: borderline
            ? LegalCheckStatus.reviewRequired
            : (mrpMm >= required ? LegalCheckStatus.pass : LegalCheckStatus.fail),
        ruleReference: 'Rule 7 Table-I',
        explanation: borderline
            ? 'BORDERLINE: MRP numeral height ${mrpMm.toStringAsFixed(2)} mm is within ±0.30 mm of the ${required.toStringAsFixed(2)} mm threshold. Officer review recommended.'
            : mrpMm >= required
                ? 'MRP numeral height ${mrpMm.toStringAsFixed(2)} mm (officer steel-ruler reading) satisfies the ${required.toStringAsFixed(2)} mm threshold.'
                : 'FAIL: MRP numeral height ${mrpMm.toStringAsFixed(2)} mm (officer steel-ruler reading) is below the ${required.toStringAsFixed(2)} mm threshold.',
      ));
    }

    // Net Qty height
    final netQtyMm = double.tryParse(_netQtyController.text);
    if (netQtyMm != null && netQtyMm > 0) {
      final borderline = (netQtyMm - required).abs() <= 0.30;
      measurements.add(ScanMeasurement(
        fieldId: 'MEAS_NETQTY',
        fieldName: 'Net Quantity Numeral Height (Steel Ruler)',
        targetHeightPx: 0.0,
        measuredHeightMm: netQtyMm,
        requiredHeightMm: required,
        status: borderline
            ? LegalCheckStatus.reviewRequired
            : (netQtyMm >= required ? LegalCheckStatus.pass : LegalCheckStatus.fail),
        ruleReference: 'Rule 7 Table-I',
        explanation: borderline
            ? 'BORDERLINE: Net quantity numeral height ${netQtyMm.toStringAsFixed(2)} mm is within ±0.30 mm of the ${required.toStringAsFixed(2)} mm threshold.'
            : netQtyMm >= required
                ? 'Net quantity numeral height ${netQtyMm.toStringAsFixed(2)} mm (officer steel-ruler reading) satisfies the ${required.toStringAsFixed(2)} mm threshold.'
                : 'FAIL: Net quantity numeral height ${netQtyMm.toStringAsFixed(2)} mm (officer steel-ruler reading) is below the ${required.toStringAsFixed(2)} mm threshold.',
      ));
    }

    // Expiry height (required >= 2.00 mm per Rule 7)
    final expiryMm = double.tryParse(_expiryController.text);
    if (expiryMm != null && expiryMm > 0) {
      measurements.add(ScanMeasurement(
        fieldId: 'MEAS_EXPIRY',
        fieldName: 'Expiry / Best-Before Height (Steel Ruler)',
        targetHeightPx: 0.0,
        measuredHeightMm: expiryMm,
        requiredHeightMm: 2.00,
        status: (expiryMm - 2.00).abs() <= 0.30
            ? LegalCheckStatus.reviewRequired
            : (expiryMm >= 2.00 ? LegalCheckStatus.pass : LegalCheckStatus.fail),
        ruleReference: 'Rule 7',
        explanation: expiryMm >= 2.00
            ? 'Expiry text height ${expiryMm.toStringAsFixed(2)} mm (officer steel-ruler reading) satisfies the 2.00 mm threshold.'
            : 'FAIL: Expiry text height ${expiryMm.toStringAsFixed(2)} mm (officer steel-ruler reading) is below the 2.00 mm threshold.',
      ));
    }

    return measurements;
  }

  void _submit() {
    final measurements = _buildMeasurements();
    if (measurements.isEmpty) {
      HapticFeedback.heavyImpact();
      setState(() => _hasError = true);
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(measurements);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.9,
      minChildSize: 0.5,
      builder: (ctx, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
        child: ListView(
          controller: scrollController,
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 20,
            bottom: MediaQuery.of(ctx).padding.bottom + 20,
          ),
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Header
            StaggeredEntrance(
              index: 0,
              child: Row(
                children: [
                  Container(
                    width: 42, height: 42,
                    decoration: const BoxDecoration(color: AppColors.warningContainer, shape: BoxShape.circle),
                    child: const Icon(Icons.straighten_rounded, size: 22, color: AppColors.warningAmber),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Manual Height Measurement',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                        Text(
                          '₹10 coin calibration unavailable — enter steel-ruler readings',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            StaggeredEntrance(
              index: 1,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warningContainer,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.accentGold.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.warningAmber),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Required height for PDP area ${widget.pdpAreaCm2.toStringAsFixed(0)} cm²: ${_requiredHeight.toStringAsFixed(2)} mm (Rule 7 Table-I).\nPlace a steel ruler alongside the text and read the height in millimetres.',
                        style: const TextStyle(fontSize: 11, color: AppColors.warningText, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // MRP input
            StaggeredEntrance(
              index: 2,
              child: _buildMmInput(
                controller: _mrpController,
                label: 'MRP Numeral Height (mm) *',
                hint: 'e.g. 2.94',
                icon: Icons.currency_rupee_rounded,
              ),
            ),
            const SizedBox(height: 12),

            // Net Qty input
            StaggeredEntrance(
              index: 3,
              child: _buildMmInput(
                controller: _netQtyController,
                label: 'Net Quantity Numeral Height (mm)',
                hint: 'e.g. 2.67',
                icon: Icons.scale_rounded,
              ),
            ),
            const SizedBox(height: 12),

            // Expiry input
            StaggeredEntrance(
              index: 4,
              child: _buildMmInput(
                controller: _expiryController,
                label: 'Expiry / Best-Before Height (mm)',
                hint: 'e.g. 1.50 (min 2.00)',
                icon: Icons.event_outlined,
              ),
            ),

            if (_hasError) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.failContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.error_outline_rounded, size: 16, color: AppColors.failRed),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Enter at least the MRP height reading in mm to proceed.',
                        style: TextStyle(fontSize: 11, color: AppColors.failRed),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 18),
            StaggeredEntrance(
              index: 5,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryNavy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text(
                    'CONFIRM OFFICER MEASUREMENTS',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            StaggeredEntrance(
              index: 6,
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(ctx).pop<List<ScanMeasurement>>(null),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textTertiary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('SKIP — CANNOT MEASURE (mark all as unmeasurable)', style: TextStyle(fontSize: 11)),
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Center(
              child: Text(
                'Officer-entered readings carry statutory precedence and are hash-stamped with the audit.',
                style: TextStyle(fontSize: 10, color: AppColors.textTertiary, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMmInput({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^[0-9]*\.?[0-9]{0,2}')),
      ],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: AppColors.secondaryNavy),
        suffixText: 'mm',
        suffixStyle: const TextStyle(color: AppColors.textTertiary, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
