import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../theme/app_colors.dart';
import '../../models/product.dart';
import '../../routing/app_router.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:async';

/// Live GS1 EAN-13 Barcode Scanner — camera opens with a barcode-shaped
/// scan window (wider than tall, like a real barcode). Auto-detects the
/// code, queries the registry, and auto-fills product details.
class BarcodeScannerPage extends StatefulWidget {
  final bool isConsumerScan;
  const BarcodeScannerPage({super.key, this.isConsumerScan = false});

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  MobileScannerController? _controller;
  bool _isScanning = true;
  bool _hasResult = false;
  String _scannedCode = '';
  String _statusText = 'Align the GS1 barcode within the frame';
  Product? _resolvedProduct;
  Color _statusColor = AppColors.textSecondary;
  bool _isLookingUp = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      formats: const [BarcodeFormat.ean13, BarcodeFormat.ean8],
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _onBarcodeDetected(BarcodeCapture capture) {
    if (_hasResult || !_isScanning) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final code = barcodes.first.rawValue ?? '';
    if (code.isEmpty) return;

    HapticFeedback.mediumImpact();
    setState(() {
      _isScanning = false;
      _hasResult = true;
      _scannedCode = code;
      _statusText = 'Barcode detected: $code';
      _statusColor = AppColors.passGreen;
    });

    // Vibrate and stop scanning
    _controller?.stop();

    // Resolve product from registry
    _resolveProduct(code);
  }

  Future<void> _resolveProduct(String gtin) async {
    setState(() => _isLookingUp = true);
    Product? product;

    // 1. Known demo products
    if (gtin == '8906139071886') {
      product = Product.demoAgropureSooji();
    } else if (gtin == '8908018077941') {
      product = Product.demoHariDhanJeera();
    } else if (gtin == '8901725016838') {
      product = Product.demoAashirvaadSalt();
    } else if (gtin == '8906008812190') {
      product = Product.demoUttamSugar();
    } else if (gtin == '8901030022180') {
      product = Product.demoTataSalt();
    } else {
      // 2. Query backend product lookup
      try {
        final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
        final lookupUri = Uri.parse(
            'https://legalmetrology-control-room.renu8059r.workers.dev/api/product/lookup/$gtin');
        final req = await client.getUrl(lookupUri);
        final resp = await req.close();
        if (resp.statusCode == 200) {
          final body = await resp.transform(utf8.decoder).join();
          final data = jsonDecode(body) as Map<String, dynamic>;
          if (data['found'] == true || data['product_name'] != null) {
            product = Product(
              id: 'prod-$gtin',
              gtin: gtin,
              productName: data['product_name'] ?? 'Decoded Commodity ($gtin)',
              genericName: data['generic_name'] ?? 'Packaged Retail Commodity',
              sku: 'SKU-${gtin.length > 6 ? gtin.substring(gtin.length - 6) : gtin}',
              category: data['category'] ?? 'Retail FMCG',
              declaredNetQuantityValue: (data['declared_net_quantity_value'] ?? 1.0) is int
                  ? (data['declared_net_quantity_value'] as int).toDouble()
                  : (data['declared_net_quantity_value'] as num?)?.toDouble() ?? 1.0,
              declaredNetQuantityUnit: data['declared_net_quantity_unit'] ?? 'kg',
              nominalPdpAreaCm2: (data['nominal_pdp_area_cm2'] ?? 180.0) is int
                  ? (data['nominal_pdp_area_cm2'] as int).toDouble()
                  : (data['nominal_pdp_area_cm2'] as num?)?.toDouble() ?? 180.0,
              mrpInr: (data['mrp_inr'] ?? 0.0) is int
                  ? (data['mrp_inr'] as int).toDouble()
                  : (data['mrp_inr'] as num?)?.toDouble() ?? 0.0,
              manufacturerName: data['manufacturer_name'] ?? 'Declared on Package',
              manufacturerAddress: data['manufacturer_address'] ?? 'Declared on Package',
              pinCode: data['pin_code'] ?? '',
            );
          }
        }
      } catch (_) {
        // offline fallback
      }
    }

    // 3. Fallback generic product (officer will fill in details)
    product ??= Product(
      id: 'prod-$gtin',
      gtin: gtin,
      productName: 'Scanned Commodity ($gtin)',
      genericName: 'Packaged Retail Commodity',
      sku: 'SKU-${gtin.length > 6 ? gtin.substring(gtin.length - 6) : gtin}',
      category: 'Retail FMCG',
      declaredNetQuantityValue: 1.0,
      declaredNetQuantityUnit: 'kg',
      nominalPdpAreaCm2: 180.0,
      mrpInr: 0.0,
      manufacturerName: 'Auto-detected from barcode scan',
      manufacturerAddress: 'Scan barcode for details',
      pinCode: '',
    );

    if (mounted) {
      setState(() {
        _resolvedProduct = product;
        _isLookingUp = false;
        _statusText = 'Product identified: ${product!.productName}';
        _statusColor = AppColors.passGreen;
      });
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Scan GS1 Barcode', style: TextStyle(color: Colors.white, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        elevation: 0,
      ),
      body: Stack(
        children: [
          // ---- Camera feed ----
          MobileScanner(
            controller: _controller!,
            onDetect: _onBarcodeDetected,
          ),

          // ---- Barcode-shaped scan window overlay (wider than tall) ----
          if (_isScanning) ...[
            // Dimmed background with cutout
            CustomPaint(
              painter: _ScanOverlayPainter(),
              size: MediaQuery.of(context).size,
            ),
            // Corner brackets around the scan area
            Center(
              child: Container(
                width: 280,
                height: 130,
                decoration: BoxDecoration(
                  border: Border.all(color: _hasResult ? AppColors.passGreen : Colors.white70, width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _hasResult
                    ? const Center(
                        child: Icon(Icons.check_circle_rounded, color: AppColors.passGreen, size: 48),
                      )
                    : null,
              ),
            ),
            // Label
            Positioned(
              bottom: MediaQuery.of(context).size.height * 0.28,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _statusText,
                    style: TextStyle(color: _statusColor, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],

          // ---- Result panel ----
          if (_hasResult) ...[
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.only(
                  left: 20, right: 20, top: 18,
                  bottom: MediaQuery.of(context).padding.bottom + 18,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: const BoxDecoration(color: AppColors.passContainer, shape: BoxShape.circle),
                          child: const Icon(Icons.barcode_reader, size: 20, color: AppColors.passGreen),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'GS1 EAN-13 Decoded',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                              ),
                              Text(
                                _scannedCode,
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.primaryNavy, letterSpacing: 0.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_isLookingUp)
                      const Center(child: Padding(
                        padding: EdgeInsets.all(8),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ))
                    else ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariantLight,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _infoRow('Product', _resolvedProduct?.productName ?? 'Unknown'),
                            _infoRow('Category', _resolvedProduct?.category ?? 'N/A'),
                            _infoRow('Net Qty', '${_resolvedProduct?.declaredNetQuantityValue ?? '?'} ${_resolvedProduct?.declaredNetQuantityUnit ?? ''}'),
                            _infoRow('Manufacturer', _resolvedProduct?.manufacturerName ?? 'N/A'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _resetScan,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primaryNavy,
                                side: const BorderSide(color: AppColors.primaryNavy),
                                minimumSize: const Size.fromHeight(46),
                              ),
                              child: const Text('SCAN AGAIN'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: () {
                                HapticFeedback.mediumImpact();
                                Navigator.of(context).pushReplacementNamed(
                                  AppRouter.inspection,
                                  arguments: {
                                    'task': null,
                                    'product': _resolvedProduct,
                                    'created_from': widget.isConsumerScan ? 'CONSUMER_SCAN' : 'UNSCHEDULED_CHECK',
                                    'location': 'Barcode Scan',
                                  },
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryNavy,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(46),
                              ),
                              child: const Text('PROCEED TO INSPECTION'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _resetScan() {
    setState(() {
      _hasResult = false;
      _isScanning = true;
      _scannedCode = '';
      _resolvedProduct = null;
      _statusText = 'Align the GS1 barcode within the frame';
      _statusColor = AppColors.textSecondary;
    });
    _controller?.start();
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textTertiary, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}

/// Paints the dimmed overlay with a barcode-shaped cutout in the center.
class _ScanOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black54;
    final cutoutRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: 280,
      height: 130,
    );
    final outerPath = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final cutoutPath = Path()..addRRect(RRect.fromRectAndRadius(cutoutRect, const Radius.circular(8)));
    final combined = Path.combine(PathOperation.difference, outerPath, cutoutPath);
    canvas.drawPath(combined, paint);

    // Corner brackets
    final bracketPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final bracketLength = 24.0;
    final r = cutoutRect;

    // Top-left
    canvas.drawLine(Offset(r.left - 2, r.top), Offset(r.left - 2, r.top + bracketLength), bracketPaint);
    canvas.drawLine(Offset(r.left - 2, r.top), Offset(r.left + bracketLength, r.top), bracketPaint);
    // Top-right
    canvas.drawLine(Offset(r.right + 2, r.top), Offset(r.right + 2, r.top + bracketLength), bracketPaint);
    canvas.drawLine(Offset(r.right + 2, r.top), Offset(r.right - bracketLength, r.top), bracketPaint);
    // Bottom-left
    canvas.drawLine(Offset(r.left - 2, r.bottom), Offset(r.left - 2, r.bottom - bracketLength), bracketPaint);
    canvas.drawLine(Offset(r.left - 2, r.bottom), Offset(r.left + bracketLength, r.bottom), bracketPaint);
    // Bottom-right
    canvas.drawLine(Offset(r.right + 2, r.bottom), Offset(r.right + 2, r.bottom - bracketLength), bracketPaint);
    canvas.drawLine(Offset(r.right + 2, r.bottom), Offset(r.right - bracketLength, r.bottom), bracketPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
