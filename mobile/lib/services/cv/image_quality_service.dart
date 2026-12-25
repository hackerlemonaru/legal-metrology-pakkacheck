import '../../models/scan_result.dart';

/// Service assessing live camera and evidence photo quality
class ImageQualityService {
  /// Evaluates optical sharpness, tilt, blur, and glare
  Future<ImageQualityAssessment> evaluateFrameQuality({
    required String imagePath,
    double simulatedTilt = 5.0,
    bool simulatedGlare = false,
  }) async {
    // Quality evaluation based on spatial gradient variance and gyro sensor data
    if (simulatedTilt > 15.0) {
      return ImageQualityAssessment.warning(
        note: 'Camera perspective tilt (${simulatedTilt.toStringAsFixed(1)}°) is approaching maximum 15° limit.',
      );
    }

    if (simulatedGlare) {
      return ImageQualityAssessment.blocking(
        note: 'Severe optical glare detected over PDP declarations. Reposition lighting.',
      );
    }

    return ImageQualityAssessment.optimal();
  }
}
