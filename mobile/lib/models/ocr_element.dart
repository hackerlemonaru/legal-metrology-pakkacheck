import 'scan_result.dart';

/// Individual OCR Character/Word Element with exact bounding box
class OcrElement {
  final String text;
  final BoundingBox2D boundingBox;
  final double confidence;

  const OcrElement({
    required this.text,
    required this.boundingBox,
    this.confidence = 0.95,
  });

  double get heightPx => boundingBox.height;
  double get widthPx => boundingBox.width;

  Map<String, dynamic> toJson() => {
        'text': text,
        'bounding_box': {
          'xMin': boundingBox.xMin,
          'yMin': boundingBox.yMin,
          'xMax': boundingBox.xMax,
          'yMax': boundingBox.yMax,
        },
        'height_px': heightPx,
        'width_px': widthPx,
        'confidence': confidence,
      };
}

/// OCR Text Line composed of elements
class OcrLine {
  final String text;
  final BoundingBox2D boundingBox;
  final List<OcrElement> elements;
  final double confidence;

  const OcrLine({
    required this.text,
    required this.boundingBox,
    required this.elements,
    this.confidence = 0.95,
  });
}

/// OCR Text Block composed of lines
class OcrBlock {
  final String text;
  final BoundingBox2D boundingBox;
  final List<OcrLine> lines;
  final String script; // 'Latin', 'Devanagari'
  final double confidence;

  const OcrBlock({
    required this.text,
    required this.boundingBox,
    required this.lines,
    this.script = 'Latin',
    this.confidence = 0.95,
  });
}

/// Selected Target Element for Legal Height Measurement
class TargetElementSelection {
  final String fieldId;
  final String fieldName;
  final OcrElement selectedElement;
  final String parentLineText;
  final double heightPx;
  final double widthPx;
  final double confidence;
  final bool isConfident;
  final String? reviewReason;

  const TargetElementSelection({
    required this.fieldId,
    required this.fieldName,
    required this.selectedElement,
    required this.parentLineText,
    required this.heightPx,
    required this.widthPx,
    required this.confidence,
    this.isConfident = true,
    this.reviewReason,
  });
}
