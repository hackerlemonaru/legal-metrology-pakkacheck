import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../models/product.dart';
import '../../widgets/custom_button.dart';
import '../../routing/app_router.dart';

class UnscheduledCheckPage extends StatefulWidget {
  const UnscheduledCheckPage({super.key});

  @override
  State<UnscheduledCheckPage> createState() => _UnscheduledCheckPageState();
}

class _UnscheduledCheckPageState extends State<UnscheduledCheckPage> {
  final _locationController = TextEditingController(text: 'Modern Wholesale Mart, Sector 18');
  final _reasonController = TextEditingController(text: 'Market Sampling & Statutory Verification');
  Product? _selectedProduct;
  bool _useManualGtin = false;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      appBar: AppBar(
        title: const Text('Unscheduled Check'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accentGoldLight,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.accentGold, width: 0.8),
                ),
                child: const Text(
                  'STATUTORY FIELD RAID / SURPRISE CHECK',
                  style: TextStyle(
                    color: AppColors.accentGold,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Initiate Unscheduled Audit',
                style: TextStyle(
                  color: AppColors.primaryNavy,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Unscheduled checks utilize the identical calibrated inspection engine as scheduled tasks. Product identity is determined dynamically from the captured barcode.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 20),

              // Form Details Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _locationController,
                      decoration: const InputDecoration(
                        labelText: 'Market Location / Retailer Address *',
                        prefixIcon: Icon(Icons.storefront_outlined, size: 20),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _reasonController,
                      decoration: const InputDecoration(
                        labelText: 'Audit Rationale / Officer Note *',
                        prefixIcon: Icon(Icons.notes_outlined, size: 20),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Identification Mode Switcher
                    const Text(
                      'PRODUCT IDENTIFICATION METHOD',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primaryNavy),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() { _useManualGtin = false; _selectedProduct = null; }),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: !_useManualGtin ? const Color(0xFFEFF6FF) : AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: !_useManualGtin ? AppColors.primaryNavy : AppColors.borderLight, width: 1.5),
                              ),
                              child: const Column(
                                children: [
                                  Icon(Icons.qr_code_scanner, size: 20, color: AppColors.primaryNavy),
                                  SizedBox(height: 4),
                                  Text('Scan Barcode', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() { _useManualGtin = true; }),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: _useManualGtin ? const Color(0xFFEFF6FF) : AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: _useManualGtin ? AppColors.primaryNavy : AppColors.borderLight, width: 1.5),
                              ),
                              child: const Column(
                                children: [
                                  Icon(Icons.keyboard_outlined, size: 20, color: AppColors.primaryNavy),
                                  SizedBox(height: 4),
                                  Text('Manual / Preset', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (!_useManualGtin) ...[
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRouter.barcodeScanner);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.primaryNavy, width: 1.5),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38, height: 38,
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryNavy,
                                  borderRadius: BorderRadius.all(Radius.circular(8)),
                                ),
                                child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 20),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Open Live GS1 Barcode Scanner',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryNavy),
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.primaryNavy),
                            ],
                          ),
                        ),
                      ),
                    ],

                    if (_useManualGtin) ...[
                      const SizedBox(height: 14),
                      DropdownButtonFormField<Product>(
                        value: _selectedProduct,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Select Verified Commodity'),
                        items: [
                          DropdownMenuItem(
                            value: Product.demoAgropureSooji(),
                            child: const Text('Agropure Sooji 500 g (8906139071886)'),
                          ),
                          DropdownMenuItem(
                            value: Product.demoHariDhanJeera(),
                            child: const Text('Hari Dhan Jeera 100 g (8908018077941)'),
                          ),
                          DropdownMenuItem(
                            value: Product.demoAashirvaadSalt(),
                            child: const Text('Aashirvaad Iodized Salt 1kg (8901725016838)'),
                          ),
                          DropdownMenuItem(
                            value: Product.demoUttamSugar(),
                            child: const Text('Uttam Sulphurfree Sugar 1kg (8906008812190)'),
                          ),
                          DropdownMenuItem(
                            value: Product.demoTataSalt(),
                            child: const Text('Tata Salt 1kg (8901030022180)'),
                          ),
                        ],
                        onChanged: (p) => setState(() => _selectedProduct = p),
                      ),
                    ],
                  ],
                ),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.failContainer,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.failRed),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.failRed, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: AppColors.failText, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              InstitutionalButton(
                label: 'PROCEED TO CALIBRATED SCAN',
                icon: Icons.camera_alt_outlined,
                width: double.infinity,
                onPressed: () {
                  final location = _locationController.text.trim();
                  if (location.isEmpty) {
                    setState(() => _errorMessage = 'Enter the market location / retailer address.');
                    return;
                  }
                  if (_useManualGtin && _selectedProduct == null) {
                    setState(() => _errorMessage = 'Select a verified commodity, or switch to Scan Barcode.');
                    return;
                  }
                  setState(() => _errorMessage = null);
                  Navigator.of(context).pushNamed(
                    AppRouter.inspection,
                    arguments: {
                      'task': null,
                      'product': _useManualGtin ? _selectedProduct : null,
                      'created_from': 'UNSCHEDULED_CHECK',
                      'location': location,
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
