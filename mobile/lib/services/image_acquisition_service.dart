import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class AcquiredPhoto {
  final String path;
  final String sha256Hash;
  final int fileSizeBytes;
  final DateTime timestamp;

  const AcquiredPhoto({
    required this.path,
    required this.sha256Hash,
    required this.fileSizeBytes,
    required this.timestamp,
  });
}

/// Robust Real Photo Acquisition Service
/// Acquires real image files from device camera or filesystem, calculates cryptographic SHA-256 hashes,
/// and enforces strict non-empty file validation.
class ImageAcquisitionService {
  static final ImageAcquisitionService _instance = ImageAcquisitionService._internal();
  factory ImageAcquisitionService() => _instance;
  ImageAcquisitionService._internal();

  final ImagePicker _picker = ImagePicker();

  /// Capture still photo using device hardware camera
  Future<AcquiredPhoto?> captureFromCamera() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 92,
        maxWidth: 2400,
        maxHeight: 3200,
      );
      if (file == null) return null;
      return await _processXFile(file);
    } catch (e) {
      return null;
    }
  }

  /// Select real image from device storage / gallery
  Future<AcquiredPhoto?> selectFromStorage() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 95,
      );
      if (file == null) return null;
      return await _processXFile(file);
    } catch (e) {
      return null;
    }
  }

  /// Process acquired image file, calculate SHA-256 hash, and validate non-empty bytes
  Future<AcquiredPhoto?> _processXFile(XFile file) async {
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return null;

    final hash = sha256.convert(bytes).toString();

    // Copy to persistent application documents directory
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final targetPath = '${appDir.path}/evidence_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedFile = await File(file.path).copy(targetPath);

      return AcquiredPhoto(
        path: savedFile.path,
        sha256Hash: hash,
        fileSizeBytes: bytes.length,
        timestamp: DateTime.now(),
      );
    } catch (_) {
      // Fallback to original temporary path
      return AcquiredPhoto(
        path: file.path,
        sha256Hash: hash,
        fileSizeBytes: bytes.length,
        timestamp: DateTime.now(),
      );
    }
  }

  /// Create validated photo from an existing local test file path (e.g. for development test images)
  Future<AcquiredPhoto?> loadFromLocalPath(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) return null;

    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return null;

    final hash = sha256.convert(bytes).toString();
    return AcquiredPhoto(
      path: file.path,
      sha256Hash: hash,
      fileSizeBytes: bytes.length,
      timestamp: DateTime.now(),
    );
  }
}
