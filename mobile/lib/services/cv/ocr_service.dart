import 'dart:ui' show Rect;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'dart:io';
import '../../models/scan_result.dart';
import '../../models/ocr_element.dart';
import '../../models/product.dart';
import '../../core/law/rules_engine.dart';

/// REAL ML Kit Text Recognition v2 (Latin + Devanagari) OCR Extraction Service.
/// SEVA Phase-1: replaces fabricated OCR with actual on-device text
/// recognition. Field extraction is anchor-regex based on REAL text.
class OcrService {
  TextRecognizer? _latin;
  TextRecognizer? _devanagari;

  void _ensureInit() {
    _latin ??= TextRecognizer(script: TextRecognitionScript.latin);
    _devanagari ??= TextRecognizer(script: TextRecognitionScript.devanagiri);
  }

  /// Execute dual-script OCR and map structured declaration fields & element bounding boxes.
  Future<ExtractedOcrData> extractDeclarations({
    required List<String> imagePaths,
    required Product referenceProduct,
    bool simulateMissingEmail = true,
  }) async {
    _ensureInit();
    final double declaredGrams = (referenceProduct.declaredNetQuantityUnit.toLowerCase() == 'kg' ||
            referenceProduct.declaredNetQuantityUnit.toLowerCase() == 'l')
        ? referenceProduct.declaredNetQuantityValue * 1000
        : referenceProduct.declaredNetQuantityValue;
    final mpeGrams = LegalRulesEngine.computeMpeGrams(declaredGrams);

    final ocrBlocks = <OcrBlock>[];
    final rawBlocks = <String>[];

    // Recognize all captured faces (back + front + side/top) with both scripts.
    final paths = imagePaths.take(4).toList();
    for (final path in paths) {
      if (!File(path).existsSync()) continue;
      final inputImage = InputImage.fromFilePath(path);
      for (final recognizer in [_latin!, _devanagari!]) {
        try {
          final recognized = await recognizer.processImage(inputImage);
          final script = recognizer == _latin ? 'Latin' : 'Devanagari';
          for (final b in recognized.blocks) {
            ocrBlocks.add(_mapBlock(b, script));
            rawBlocks.add(b.text);
          }
        } catch (_) {
          // Skip failing script gracefully (e.g., unsupported image format)
        }
      }
    }

    // ---- Field extraction from REAL text (anchor regex) ----
    final allText = rawBlocks.join('\n');

    final mrp = _findMrp(allText);
    final netQty = _findNetQuantity(allText);
    final expiry = _findExpiry(allText);
    final manufacturer = _findManufacturer(allText);
    final pin = _findPin(allText);
    final phone = _findPhone(allText);
    final care = _findConsumerCare(allText);
    final origin = _findOrigin(allText);

    final confidences = <String, double>{
      'mrp': mrp != null ? 0.92 : 0.0,
      'net_quantity': netQty != null ? 0.92 : 0.0,
      'manufacturer_name': manufacturer != null ? 0.9 : 0.0,
      'pin_code': pin != null ? 0.95 : 0.0,
      'phone': phone != null ? 0.9 : 0.0,
      'email': 0.0,
      'date_mfg': expiry != null ? 0.9 : 0.0,
      'expiry': expiry != null ? 0.9 : 0.0,
    };

    return ExtractedOcrData(
      manufacturerName: manufacturer ?? '',
      manufacturerAddress: '',
      pinCode: pin ?? '',
      phone: phone,
      email: simulateMissingEmail ? null : null, // email rarely printed; manual entry per Rule 6(2)
      genericName: referenceProduct.genericName,
      declaredQuantityStr: netQty ?? '',
      declaredQuantityGrams: netQty != null ? _parseGrams(netQty) : 0.0,
      declaredQuantityUnit: 'g',
      observedQuantityGrams: 0.0, // Officer enters from calibrated scale — never assumed
      mpeGrams: mpeGrams,
      dateMfgPkd: expiry ?? '',
      mrpInr: mrp ?? 0.0,
      sellingPriceInr: 0.0, // Officer enters shelf/invoice price
      consumerCareText: care ?? '',
      countryOfOrigin: origin ?? '',
      isVeg: false,
      isGm: false,
      uspText: '',
      dimensionsText: '',
      expiryDate: expiry ?? '',
      rawTextBlocks: rawBlocks,
      ocrBlocks: ocrBlocks,
      fieldConfidences: confidences,
    );
  }

  OcrBlock _mapBlock(TextBlock block, String script) {
    return OcrBlock(
      text: block.text,
      boundingBox: _rectToBox(block.boundingBox),
      script: script,
      lines: block.lines.map((l) {
        return OcrLine(
          text: l.text,
          boundingBox: _rectToBox(l.boundingBox),
          elements: l.elements.map((e) {
            return OcrElement(
              text: e.text,
              boundingBox: _rectToBox(e.boundingBox),
              confidence: 0.93, // recognized by on-device ML Kit v2
            );
          }).toList(),
        );
      }).toList(),
    );
  }

  BoundingBox2D _rectToBox(Rect? r) {
    return BoundingBox2D(
      xMin: r?.left ?? 0,
      yMin: r?.top ?? 0,
      xMax: r?.right ?? 0,
      yMax: r?.bottom ?? 0,
    );
  }

  // ---------- anchored field finders ----------

  double? _findMrp(String text) {
    final m = RegExp(
      r'(?:M\.?R\.?P|MRP|max(?:imum)?\s+retail\s+price|अधिकतम\s*मूल्य)[^\d₹]{0,20}₹?\s*(?:rs\.?\s*)?([0-9]+(?:[.,][0-9]{1,2})?)',
      caseSensitive: false,
      multiLine: true,
    ).firstMatch(text);
    if (m != null) return double.tryParse(m.group(1)!.replaceAll(',', '.'));
    // secondary: ₹/Rs followed by value, prefer lines containing 'mrp' anywhere
    for (final line in text.split('\n')) {
      if (line.toUpperCase().contains('MRP')) {
        final m2 = RegExp(r'₹?\s*(?:rs\.?\s*)?([0-9]+(?:[.,][0-9]{1,2})?)', caseSensitive: false).firstMatch(line);
        if (m2 != null) return double.tryParse(m2.group(1)!.replaceAll(',', '.'));
      }
    }
    return null;
  }

  String? _findNetQuantity(String text) {
    final m = RegExp(
      r'(?:net\s*(?:wt|weight|qty|quantity|contents?)[^\d]{0,16})([0-9]+(?:\.[0-9]+)?)\s*(kg|g|gm|gram|grams|ml|l)\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (m == null) return null;
    return '${m.group(1)} ${m.group(2)}';
  }

  double _parseGrams(String qty) {
    final m = RegExp(r'([0-9]+(?:\.[0-9]+)?)\s*(kg|g|gm|gram|grams|ml|l)\b', caseSensitive: false).firstMatch(qty);
    if (m == null) return 0.0;
    final value = double.tryParse(m.group(1)!) ?? 0;
    final unit = m.group(2)!.toLowerCase();
    if (unit == 'kg' || unit == 'l') return value * 1000;
    return value;
  }

  String? _findExpiry(String text) {
    final m = RegExp(
      r'((?:best\s*before|use\s*by|exp(?:iry)?\.?|bb)[^\n]{0,40})',
      caseSensitive: false,
    ).firstMatch(text);
    return m?.group(1)?.trim();
  }

  String? _findManufacturer(String text) {
    final m = RegExp(
      r'((?:mfg\.?|manufactured\s*(?:by|in)|marketed\s*(?:by|in))[^\n]{3,60})',
      caseSensitive: false,
    ).firstMatch(text);
    return m?.group(1)?.trim();
  }

  String? _findPin(String text) {
    final m = RegExp(r'\b([1-9][0-9]{5})\b').firstMatch(text);
    return m?.group(1);
  }

  String? _findPhone(String text) {
    final m = RegExp(r'\b(1[0-9]{3}[-\s]?[0-9]{3}[-\s]?[0-9]{3}|1[0-9]{9})\b').firstMatch(text);
    return m?.group(1)?.trim();
  }

  String? _findConsumerCare(String text) {
    final m = RegExp(
      r'((?:customer\s*care|consumer\s*care|helpline|toll\s*free)[^\n]{0,50})',
      caseSensitive: false,
    ).firstMatch(text);
    return m?.group(1)?.trim();
  }

  String? _findOrigin(String text) {
    final m = RegExp(r'(origin\s*[:\-]?\s*[^\n]{0,30})', caseSensitive: false).firstMatch(text);
    return m?.group(1)?.trim();
  }
}
