import '../../models/ocr_element.dart';

/// Reusable Target Element Selector for Rule 7 Height Measurements
/// Dynamically extracts exact pixel bounding boxes directly from OCR elements.
/// SEVA Phase-1: anchor-token → nearest-numeral logic (handles MRP printed
/// in different positions/spacings), with next-line fallback.
class TextMeasurementTargetSelector {
  static const _mrpAnchors = ['MRP', 'M.R.P', 'MAXIMUM RETAIL PRICE', 'अधिकतम मूल्य', '₹', 'RS.'];
  static const _numRe = r'^[₹]?\s*(?:rs\.?|inr)?\s*[0-9]+(?:[.,][0-9]{1,2})?.?$';

  bool _lineHasAnchor(String upper) {
    for (final a in _mrpAnchors) {
      if (upper.contains(a)) return true;
    }
    return false;
  }

  bool _isNumeral(String raw) {
    final cleaned = raw.trim().toUpperCase().replaceAll(' ', '');
    if (cleaned.isEmpty) return false;
    return RegExp(_numRe).hasMatch(cleaned) && RegExp(r'[0-9]').hasMatch(cleaned);
  }

  /// Selects the MRP numeral element from OCR blocks.
  TargetElementSelection? selectMrpNumeral(List<OcrBlock> blocks) {
    for (final block in blocks) {
      for (int li = 0; li < block.lines.length; li++) {
        final line = block.lines[li];
        final lineTextUpper = line.text.toUpperCase();
        if (!_lineHasAnchor(lineTextUpper)) continue;

        // 1) numeral on the anchor line — prefer the element closest to the anchor
        OcrElement? best;
        int bestDist = 1 << 30;
        for (final element in line.elements) {
          if (!_isNumeral(element.text)) continue;
          final dist = element.boundingBox.xMin.toInt();
          if (dist < bestDist) {
            bestDist = dist;
            best = element;
          }
        }
        if (best != null) {
          return _sel('MEAS_MRP', 'MRP Numeral Height', best, line.text);
        }

        // 2) anchor line without numeral → first numeral on the NEXT line below
        if (li + 1 < block.lines.length) {
          final next = block.lines[li + 1];
          for (final element in next.elements) {
            if (_isNumeral(element.text)) {
              return _sel('MEAS_MRP', 'MRP Numeral Height', element, '${line.text} / ${next.text}');
            }
          }
        }
      }
    }
    return null;
  }

  TargetElementSelection _sel(String fieldId, String fieldName, OcrElement element, String parentLine) {
    return TargetElementSelection(
      fieldId: fieldId,
      fieldName: fieldName,
      selectedElement: element,
      parentLineText: parentLine,
      heightPx: element.heightPx,
      widthPx: element.widthPx,
      confidence: element.confidence,
      isConfident: element.confidence >= 0.80,
    );
  }

  /// Selects the Net Quantity numeral element from OCR blocks
  TargetElementSelection? selectNetQuantityNumeral(List<OcrBlock> blocks) {
    for (final block in blocks) {
      for (final line in block.lines) {
        final lineTextUpper = line.text.toUpperCase();
        if (lineTextUpper.contains('NET') || lineTextUpper.contains('QTY') || lineTextUpper.contains('WEIGHT') || lineTextUpper.contains('WT')) {
          for (final element in line.elements) {
            final cleaned = element.text.replaceAll(RegExp(r'[^0-9.]'), '');
            if (cleaned.isNotEmpty && double.tryParse(cleaned) != null) {
              return TargetElementSelection(
                fieldId: 'MEAS_NETQTY',
                fieldName: 'Net Quantity Numeral Height',
                selectedElement: element,
                parentLineText: line.text,
                heightPx: element.heightPx,
                widthPx: element.widthPx,
                confidence: element.confidence,
                isConfident: element.confidence >= 0.80,
              );
            }
          }
        }
      }
    }
    return null;
  }

  /// Selects the Expiry / Best-Before / Date numeral element
  TargetElementSelection? selectExpiryElement(List<OcrBlock> blocks) {
    for (final block in blocks) {
      for (final line in block.lines) {
        final lineTextUpper = line.text.toUpperCase();
        if (lineTextUpper.contains('PKD') || lineTextUpper.contains('MFG') || lineTextUpper.contains('EXP') || lineTextUpper.contains('BEST BEFORE')) {
          for (final element in line.elements) {
            if (element.text.contains('/') || element.text.contains('-') || RegExp(r'[0-9]').hasMatch(element.text)) {
              return TargetElementSelection(
                fieldId: 'MEAS_EXPIRY',
                fieldName: 'Best-Before / Expiry Declaration Height',
                selectedElement: element,
                parentLineText: line.text,
                heightPx: element.heightPx,
                widthPx: element.widthPx,
                confidence: element.confidence,
                isConfident: element.confidence >= 0.80,
              );
            }
          }
        }
      }
    }
    return null;
  }

  /// Selects Consumer Care declaration text element
  TargetElementSelection? selectConsumerCareElement(List<OcrBlock> blocks) {
    for (final block in blocks) {
      for (final line in block.lines) {
        final lineTextUpper = line.text.toUpperCase();
        if (lineTextUpper.contains('CARE') || lineTextUpper.contains('HELPLINE') || lineTextUpper.contains('CUSTOMER')) {
          if (line.elements.isNotEmpty) {
            final firstElem = line.elements.first;
            return TargetElementSelection(
              fieldId: 'MEAS_CONSUMER_CARE',
              fieldName: 'Consumer Care Declaration Height',
              selectedElement: firstElem,
              parentLineText: line.text,
              heightPx: firstElem.heightPx,
              widthPx: firstElem.widthPx,
              confidence: firstElem.confidence,
              isConfident: firstElem.confidence >= 0.80,
            );
          }
        }
      }
    }
    return null;
  }

  /// Generic Declaration Element Selector for all Rule 7 Height checks
  TargetElementSelection? selectGenericDeclarationElement({
    required List<OcrBlock> blocks,
    required String fieldId,
    required String fieldName,
    required List<String> matchKeywords,
    bool numeralOnly = false,
  }) {
    for (final block in blocks) {
      for (final line in block.lines) {
        final lineUpper = line.text.toUpperCase();
        final matches = matchKeywords.any((kw) => lineUpper.contains(kw.toUpperCase()));
        if (matches) {
          for (final element in line.elements) {
            if (numeralOnly) {
              final cleaned = element.text.replaceAll(RegExp(r'[^0-9.]'), '');
              if (cleaned.isNotEmpty && double.tryParse(cleaned) != null) {
                return TargetElementSelection(
                  fieldId: fieldId,
                  fieldName: fieldName,
                  selectedElement: element,
                  parentLineText: line.text,
                  heightPx: element.heightPx,
                  widthPx: element.widthPx,
                  confidence: element.confidence,
                  isConfident: element.confidence >= 0.80,
                );
              }
            } else {
              return TargetElementSelection(
                fieldId: fieldId,
                fieldName: fieldName,
                selectedElement: element,
                parentLineText: line.text,
                heightPx: element.heightPx,
                widthPx: element.widthPx,
                confidence: element.confidence,
                isConfident: element.confidence >= 0.80,
              );
            }
          }
        }
      }
    }
    return null;
  }
}
