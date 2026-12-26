import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import '../../models/scan_result.dart';

enum DetectionSource {
  onDeviceTflite,
  modelUnavailable,
}

/// REAL on-device YOLOv8-nano TFLite detection (SEVA Phase-1).
/// Direct pixel preprocessing (NO Canvas/PictureRecorder — those caused blank tensors).
/// Letterbox 640/pad 114 → FP16 TFLite inference → [1,8,8400] decode → class-wise NMS.
class ObjectDetectionService {
  static const List<String> expectedClasses = ['pdp', 'barcode', 'nutrition_table', 'coin'];
  static const Map<int, double> classThresholds = {
    0: 0.15, // pdp
    1: 0.35, // barcode
    2: 0.35, // nutrition_table
    3: 0.15, // coin (in-scene coin often scores low; coin calibration still validates the box)
  };
  static const double _iouThreshold = 0.50;
  static const int _inputSize = 640;

  Interpreter? _interpreter;
  bool _isModelLoaded = false;
  String _modelVersion = 'yolov8n-rdd-v1-fp16';
  String _modelSha256 = 'fed290ec09774ef62754c3ea7c3751f1fe25e64bb055173d0076bddba09cb84e';
  String _modelPath = 'assets/models/yolov8n.tflite';
  DetectionSource _detectionSource = DetectionSource.onDeviceTflite;

  bool get isModelLoaded => _isModelLoaded;
  String get modelVersion => _modelVersion;
  String get modelSha256 => _modelSha256;
  String get modelPath => _modelPath;
  DetectionSource get detectionSource => _detectionSource;

  Future<bool> loadModel({String? customModelPath}) async {
    try {
      _modelPath = customModelPath ?? 'assets/models/yolov8n.tflite';
      final options = InterpreterOptions()..threads = 4;
      try {
        options.addDelegate(XNNPackDelegate());
      } catch (_) {}
      _interpreter = await Interpreter.fromAsset(_modelPath, options: options);
      _interpreter!.allocateTensors();
      _isModelLoaded = true;
      _detectionSource = DetectionSource.onDeviceTflite;
      debugPrint('[TFLITE] Model loaded: $_modelPath');
      debugPrint('[TFLITE] Input shape: ${_interpreter!.getInputTensor(0).shape}');
      debugPrint('[TFLITE] Output shape: ${_interpreter!.getOutputTensor(0).shape}');
      return true;
    } catch (e) {
      debugPrint('[TFLITE] Model load FAILED: $e');
      _isModelLoaded = false;
      _modelVersion = 'MODEL_UNAVAILABLE';
      _detectionSource = DetectionSource.modelUnavailable;
      return false;
    }
  }

  /// Run REAL object detection on a package photo.
  /// TFLite inference runs in a background Isolate to prevent ANR.
  Future<List<DetectedObjectBox>> detectObjects({
    required String imagePath,
    double confidenceThreshold = 0.25,
    double iouThreshold = _iouThreshold,
  }) async {
    if (imagePath.isEmpty || !File(imagePath).existsSync()) return [];
    if (!_isModelLoaded) {
      final ok = await loadModel();
      if (!ok) return [];
    }
    if (_interpreter == null) return [];

    try {
      final prep = await _preprocess(imagePath);
      if (prep == null) {
        debugPrint('[TFLITE] Preprocessing returned null');
        return [];
      }
      debugPrint('[TFLITE] Preprocessed: scale=${prep.scale}, dx=${prep.dx}, dy=${prep.dy}');

      // Run inference — use IsolateInterpreter to avoid blocking main thread.
      // IMPORTANT: tflite_flutter resizes an input tensor when a nested list shape
      // does not match the model shape. Raw bytes (Uint8List) are copied as-is, so
      // the float32 input bytes are passed directly. Output is also a raw byte
      // buffer (shape [1,8,8400] float32 = 268800 bytes).
      final inputBytes = prep.tensor.buffer.asUint8List(
        prep.tensor.offsetInBytes,
        prep.tensor.lengthInBytes,
      );
      final outputBytes = Uint8List(1 * 8 * 8400 * 4);
      try {
        final isolateInterpreter = await IsolateInterpreter.create(address: _interpreter!.address);
        try {
          await isolateInterpreter.runForMultipleInputs([inputBytes], {0: outputBytes});
        } finally {
          await isolateInterpreter.close();
        }
        debugPrint('[TFLITE] Isolate inference completed');
      } catch (e) {
        debugPrint('[TFLITE] Isolate failed ($e), trying main thread...');
        _interpreter!.runForMultipleInputs([inputBytes], {0: outputBytes});
        debugPrint('[TFLITE] Main thread inference completed');
      }
      final output = Float32List.view(outputBytes.buffer, outputBytes.offsetInBytes, 1 * 8 * 8400);

      // Verify output has non-zero values
      double maxVal = 0;
      for (int i = 0; i < output.length; i++) {
        if (output[i].abs() > maxVal) maxVal = output[i].abs();
      }
      debugPrint('[TFLITE] Output max value: $maxVal');

      if (maxVal == 0) {
        debugPrint('[TFLITE] WARNING: All-zero output');
        return [];
      }

      final detections = _decode(output, prep.scale, prep.dx, prep.dy, prep.origW, prep.origH);
      debugPrint('[TFLITE] Detected ${detections.length} objects');
      return detections;
    } catch (e) {
      debugPrint('[TFLITE] detectObjects ERROR: $e');
      return [];
    }
  }

  /// Run coin detection on rotated copies of the frame (90°, 180°, 270°).
  ///
  /// The TFLite coin detector is orientation-sensitive: a coin that it misses
  /// in the upright frame is often found with high confidence after a 90° or
  /// 180° rotation. Boxes are mapped back to the original frame coordinates.
  Future<DetectedObjectBox?> detectCoinOnRotatedFrames({required String imagePath}) async {
    if (imagePath.isEmpty || !File(imagePath).existsSync()) return null;
    if (!_isModelLoaded) {
      final ok = await loadModel();
      if (!ok) return null;
    }
    ui.Codec? codec;
    ui.Image? source;
    try {
      final bytes = await File(imagePath).readAsBytes();
      codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      source = frame.image;
      final int origW = source.width;
      final int origH = source.height;
      final dir = await getTemporaryDirectory();
      DetectedObjectBox? best;
      double bestConf = 0.0;
      for (final degrees in const [90, 180, 270]) {
        final tmpPath =
            '${dir.path}/coin_rot_${degrees}_${DateTime.now().millisecondsSinceEpoch}.png';
        final okWrite = await _writeRotatedImage(source, degrees, tmpPath);
        if (!okWrite) continue;
        try {
          final dets = await detectObjects(imagePath: tmpPath);
          for (final d in dets) {
            if (d.classLabel != 'coin') continue;
            final mapped = _mapRotatedBoxToOriginal(d, degrees, origW, origH);
            if (mapped.confidence > bestConf) {
              best = mapped;
              bestConf = mapped.confidence;
            }
          }
        } finally {
          try {
            await File(tmpPath).delete();
          } catch (_) {}
        }
        if (best != null && bestConf >= 0.60) break;
      }
      return best;
    } catch (e) {
      debugPrint('[TFLITE] Rotated coin detection failed: $e');
      return null;
    } finally {
      try {
        source?.dispose();
      } catch (_) {}
      try {
        codec?.dispose();
      } catch (_) {}
    }
  }

  Future<bool> _writeRotatedImage(ui.Image source, int degrees, String outPath) async {
    ui.Picture? picture;
    ui.Image? rendered;
    try {
      final outW = degrees == 90 || degrees == 270 ? source.height : source.width;
      final outH = degrees == 90 || degrees == 270 ? source.width : source.height;
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.translate(outW / 2.0, outH / 2.0);
      canvas.rotate(degrees * math.pi / 180.0);
      canvas.drawImage(
        source,
        ui.Offset(-source.width / 2.0, -source.height / 2.0),
        ui.Paint()..filterQuality = ui.FilterQuality.high,
      );
      picture = recorder.endRecording();
      rendered = await picture.toImage(outW, outH);
      final png = await rendered.toByteData(format: ui.ImageByteFormat.png);
      if (png == null) return false;
      await File(outPath).writeAsBytes(png.buffer.asUint8List(), flush: true);
      return true;
    } catch (e) {
      debugPrint('[TFLITE] Rotate image failed: $e');
      return false;
    } finally {
      try {
        rendered?.dispose();
      } catch (_) {}
      try {
        picture?.dispose();
      } catch (_) {}
    }
  }

  DetectedObjectBox _mapRotatedBoxToOriginal(
    DetectedObjectBox d,
    int degrees,
    int origW,
    int origH,
  ) {
    final b = d.boundingBox;
    double x1, y1, x2, y2;
    if (degrees == 90) {
      // Original (x, y) -> rotated (origH - y, x).
      x1 = b.yMin;
      y1 = origH - b.xMax;
      x2 = b.yMax;
      y2 = origH - b.xMin;
    } else if (degrees == 180) {
      x1 = origW - b.xMax;
      y1 = origH - b.yMax;
      x2 = origW - b.xMin;
      y2 = origH - b.yMin;
    } else {
      // 270° clockwise (90° counter-clockwise): original (x, y) -> rotated (y, origW - x).
      x1 = origW - b.yMax;
      y1 = b.xMin;
      x2 = origW - b.yMin;
      y2 = b.xMax;
    }
    return DetectedObjectBox(
      classLabel: d.classLabel,
      classId: d.classId,
      confidence: d.confidence,
      boundingBox: BoundingBox2D(
        xMin: x1.clamp(0.0, origW.toDouble()),
        yMin: y1.clamp(0.0, origH.toDouble()),
        xMax: x2.clamp(0.0, origW.toDouble()),
        yMax: y2.clamp(0.0, origH.toDouble()),
      ),
    );
  }

  // ---------- preprocessing (NO Canvas — direct pixel copy) ----------

  Future<_PrepResult?> _preprocess(String path) async {
    try {
      final bytes = await File(path).readAsBytes();

      // Step 1: Get original dimensions
      final codec = await ui.instantiateImageCodec(Uint8List.fromList(bytes));
      final frame = await codec.getNextFrame();
      final origW = frame.image.width;
      final origH = frame.image.height;
      debugPrint('[TFLITE] Original: ${origW}x$origH');

      // Step 2: Compute letterbox target
      final scale = math.min(_inputSize / origW, _inputSize / origH);
      final nw = math.max(1, (origW * scale).round());
      final nh = math.max(1, (origH * scale).round());
      debugPrint('[TFLITE] Letterbox: ${nw}x$nh (scale=$scale)');

      // Step 3: Decode at letterbox size
      final codec2 = await ui.instantiateImageCodec(
        Uint8List.fromList(bytes),
        targetWidth: nw,
        targetHeight: nh,
      );
      final smallFrame = await codec2.getNextFrame();
      final smallImage = smallFrame.image;
      debugPrint('[TFLITE] Resized: ${smallImage.width}x${smallImage.height}');

      // Step 4: Get RGBA pixel data of the resized image
      final smallData = await smallImage.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (smallData == null) {
        debugPrint('[TFLITE] toByteData returned null');
        return null;
      }
      debugPrint('[TFLITE] Small data: ${smallData.lengthInBytes} bytes');

      // Step 5: Build the letterboxed 640x640 RGB float tensor manually
      final dx = ((_inputSize - nw) / 2).round();
      final dy = ((_inputSize - nh) / 2).round();
      final tensor = Float32List(1 * _inputSize * _inputSize * 3);

      // Fill entire tensor with pad value 114/255
      final padVal = 114.0 / 255.0;
      for (int i = 0; i < _inputSize * _inputSize; i++) {
        tensor[i * 3 + 0] = padVal;
        tensor[i * 3 + 1] = padVal;
        tensor[i * 3 + 2] = padVal;
      }

      // Copy the resized image pixels into the center (RGB from RGBA)
      for (int y = 0; y < nh; y++) {
        for (int x = 0; x < nw; x++) {
          final srcIdx = (y * nw + x) * 4; // RGBA = 4 bytes per pixel
          final dstY = y + dy;
          final dstX = x + dx;
          if (dstY < 0 || dstY >= _inputSize || dstX < 0 || dstX >= _inputSize) continue;
          final dstIdx = (dstY * _inputSize + dstX) * 3; // RGB = 3 floats per pixel
          tensor[dstIdx + 0] = smallData.getUint8(srcIdx + 0) / 255.0; // R
          tensor[dstIdx + 1] = smallData.getUint8(srcIdx + 1) / 255.0; // G
          tensor[dstIdx + 2] = smallData.getUint8(srcIdx + 2) / 255.0; // B
        }
      }

      debugPrint('[TFLITE] Tensor built: ${tensor.length} floats');
      debugPrint('[TFLITE] First 10 values: ${tensor.sublist(0, 10).map((v) => v.toStringAsFixed(3)).join(', ')}');

      return _PrepResult(tensor, scale, dx.toDouble(), dy.toDouble(), origW, origH);
    } catch (e) {
      debugPrint('[TFLITE] Preprocess ERROR: $e');
      return null;
    }
  }

  // ---------- decoding + NMS ----------

  List<DetectedObjectBox> _decode(Float32List flat, double scale, double dx, double dy, int origW, int origH) {
    const n = 8400;
    final detections = <DetectedObjectBox>[];

    for (var cid = 0; cid < 4; cid++) {
      final cname = expectedClasses[cid];
      final thresh = classThresholds[cid] ?? 0.5;
      final candidates = <_Candidate>[];

      for (var i = 0; i < n; i++) {
        final score = flat[(4 + cid) * n + i];
        if (score < thresh) continue;

        // Coordinates are normalized 0-1 in the 640 space
        final cx = flat[0 * n + i] * _inputSize;
        final cy = flat[1 * n + i] * _inputSize;
        final w = flat[2 * n + i] * _inputSize;
        final h = flat[3 * n + i] * _inputSize;

        double x1 = (cx - w / 2 - dx) / scale;
        double y1 = (cy - h / 2 - dy) / scale;
        double x2 = (cx + w / 2 - dx) / scale;
        double y2 = (cy + h / 2 - dy) / scale;
        x1 = x1.clamp(0, origW.toDouble());
        y1 = y1.clamp(0, origH.toDouble());
        x2 = x2.clamp(0, origW.toDouble());
        y2 = y2.clamp(0, origH.toDouble());

        candidates.add(_Candidate(x1, y1, x2, y2, score));
      }

      if (candidates.isNotEmpty) {
        debugPrint('[TFLITE] $cname: ${candidates.length} candidates above $thresh');
      }

      for (final idx in _nms(candidates)) {
        final c = candidates[idx];
        detections.add(DetectedObjectBox(
          classLabel: cname,
          classId: cid,
          confidence: c.score,
          boundingBox: BoundingBox2D(xMin: c.x1, yMin: c.y1, xMax: c.x2, yMax: c.y2),
        ));
      }
    }
    return detections;
  }

  List<int> _nms(List<_Candidate> cands, {double iouThreshold = _iouThreshold}) {
    final order = List<int>.generate(cands.length, (i) => i)
      ..sort((a, b) => cands[b].score.compareTo(cands[a].score));
    final keep = <int>[];
    while (order.isNotEmpty) {
      final i = order.removeAt(0);
      keep.add(i);
      order.removeWhere((j) {
        final xx1 = math.max(cands[i].x1, cands[j].x1);
        final yy1 = math.max(cands[i].y1, cands[j].y1);
        final xx2 = math.min(cands[i].x2, cands[j].x2);
        final yy2 = math.min(cands[i].y2, cands[j].y2);
        final w = math.max(0.0, xx2 - xx1);
        final h = math.max(0.0, yy2 - yy1);
        final inter = w * h;
        final union = cands[i].area + cands[j].area - inter;
        return union > 0 && inter / union > iouThreshold;
      });
    }
    return keep;
  }
}

class _PrepResult {
  final Float32List tensor;
  final double scale;
  final double dx;
  final double dy;
  final int origW;
  final int origH;
  _PrepResult(this.tensor, this.scale, this.dx, this.dy, this.origW, this.origH);
}

class _Candidate {
  final double x1, y1, x2, y2, score;
  _Candidate(this.x1, this.y1, this.x2, this.y2, this.score);
  double get area => (x2 - x1) * (y2 - y1);
}
