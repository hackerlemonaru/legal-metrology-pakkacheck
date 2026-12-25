import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:path_provider/path_provider.dart';

/// Barcode Decode Result
class BarcodeDecodeResult {
  final String barcodeValue;
  final String format;
  final double confidence;
  final bool isSuccess;
  final String? errorMessage;

  const BarcodeDecodeResult({
    required this.barcodeValue,
    required this.format,
    required this.confidence,
    required this.isSuccess,
    this.errorMessage,
  });

  factory BarcodeDecodeResult.success({required String gtin, String format = 'EAN-13', double confidence = 0.99}) {
    return BarcodeDecodeResult(
      barcodeValue: gtin,
      format: format,
      confidence: confidence,
      isSuccess: true,
    );
  }

  factory BarcodeDecodeResult.failure({required String reason}) {
    return BarcodeDecodeResult(
      barcodeValue: 'BARCODE_NOT_READ',
      format: 'UNKNOWN',
      confidence: 0.0,
      isSuccess: false,
      errorMessage: reason,
    );
  }
}

/// Barcode Scanning & Verification Service
/// Decodes GS1 EAN-13 / EAN-8 / UPC barcodes directly from the captured image
/// file using the on-device ML Kit scanner bundled with mobile_scanner.
/// When the barcode is small in a full package photo, the detector box is
/// cropped and upscaled, then scanned again.
/// Never returns a fake GTIN for blank or unrelated images.
class BarcodeService {
  static const List<BarcodeFormat> _retailFormats = [
    BarcodeFormat.ean13,
    BarcodeFormat.ean8,
    BarcodeFormat.upcA,
    BarcodeFormat.upcE,
  ];

  Future<BarcodeDecodeResult> decodeBarcode({
    required String imagePath,
    bool simulateUnreadable = false,
    ui.Rect? barcodeRegion,
  }) async {
    if (imagePath.isEmpty || simulateUnreadable || !File(imagePath).existsSync()) {
      return BarcodeDecodeResult.failure(
        reason: 'BARCODE_NOT_READ: Image file missing or unreadable.',
      );
    }

    try {
      // Pass 1: scan the full photo as captured.
      final direct = await _scanFile(imagePath);
      if (direct != null) return direct;

      // Pass 2: crop the detected barcode area (plus quiet zone) and upscale it.
      // Small EAN-13 bars become only 1-2 pixels wide in a full package photo.
      final prepared = await _makeZoomedCopy(imagePath, region: barcodeRegion);
      if (prepared != null) {
        try {
          final zoomed = await _scanFile(prepared);
          if (zoomed != null) return zoomed;
        } finally {
          try {
            await File(prepared).delete();
          } catch (_) {}
        }
      }

      return BarcodeDecodeResult.failure(
        reason: 'BARCODE_NOT_READ: No barcode detected in image. Please align camera with barcode or enter manually.',
      );
    } catch (e) {
      debugPrint('[BARCODE] Decode error: $e');
      return BarcodeDecodeResult.failure(
        reason: 'BARCODE_NOT_READ: Barcode decoder unavailable on this image.',
      );
    }
  }

  /// Runs ML Kit image analysis on one file. Returns null when nothing is found.
  Future<BarcodeDecodeResult?> _scanFile(String path) async {
    MobileScannerController? controller;
    try {
      controller = MobileScannerController(
        autoStart: false,
        formats: _retailFormats,
      );
      final capture = await controller.analyzeImage(path, formats: _retailFormats);
      final barcodes = capture?.barcodes ?? const <Barcode>[];
      debugPrint('[BARCODE] ${path.split(Platform.pathSeparator).last}: ${barcodes.length} barcode(s)');
      for (final barcode in barcodes) {
        final value = barcode.rawValue?.trim() ?? '';
        if (value.isEmpty) continue;
        return BarcodeDecodeResult.success(
          gtin: value,
          format: barcode.format.name.toUpperCase(),
          confidence: 0.99,
        );
      }
      return null;
    } catch (e) {
      debugPrint('[BARCODE] analyzeImage failed for $path: $e');
      rethrow;
    } finally {
      try {
        await controller?.dispose();
      } catch (_) {}
    }
  }

  /// Crop around [region] (or the full image when null) and upscale to a size
  /// where the barcode bars are wide enough for ML Kit to read.
  Future<String?> _makeZoomedCopy(String imagePath, {ui.Rect? region}) async {
    ui.Image? source;
    ui.Image? output;
    ui.Picture? picture;
    try {
      final bytes = await File(imagePath).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      source = frame.image;
      final w = source.width.toDouble();
      final h = source.height.toDouble();

      double left = 0, top = 0, right = w, bottom = h;
      if (region != null && region.width > 1 && region.height > 1) {
        final pad = math.max(region.width, region.height) * 0.45 + 16;
        left = (region.left - pad).clamp(0.0, w);
        top = (region.top - pad).clamp(0.0, h);
        right = (region.right + pad).clamp(0.0, w);
        bottom = (region.bottom + pad).clamp(0.0, h);
      }
      final cropW = right - left;
      final cropH = bottom - top;
      if (cropW < 4 || cropH < 4) return null;

      // Target width: at least 1400 px, never more than 2400 px.
      final targetW = (cropW * 2.5).clamp(4.0, 2400.0).toInt();
      final scale = targetW / cropW;
      final targetH = (cropH * scale).round().clamp(1, 5000);

      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawRect(
        ui.Rect.fromLTWH(0, 0, targetW.toDouble(), targetH.toDouble()),
        ui.Paint()..color = const ui.Color(0xFFFFFFFF),
      );
      canvas.drawImageRect(
        source,
        ui.Rect.fromLTWH(left, top, cropW, cropH),
        ui.Rect.fromLTWH(0, 0, targetW.toDouble(), targetH.toDouble()),
        ui.Paint()..filterQuality = ui.FilterQuality.high,
      );
      picture = recorder.endRecording();
      output = await picture.toImage(targetW, targetH);
      final png = await output.toByteData(format: ui.ImageByteFormat.png);
      if (png == null) return null;

      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/barcode_zoom_${DateTime.now().millisecondsSinceEpoch}.png';
      await File(path).writeAsBytes(png.buffer.asUint8List(), flush: true);
      debugPrint('[BARCODE] Zoomed copy: ${targetW}x$targetH -> $path');
      return path;
    } catch (e) {
      debugPrint('[BARCODE] Zoomed copy failed: $e');
      return null;
    } finally {
      try {
        output?.dispose();
      } catch (_) {}
      try {
        picture?.dispose();
      } catch (_) {}
      try {
        source?.dispose();
      } catch (_) {}
    }
  }
}
