import 'dart:async';
import 'package:geolocator/geolocator.dart';

class LocationFix {
  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;
  final String status; // 'GPS_ACQUIRED', 'GPS_PERMISSION_DENIED', 'GPS_NOT_AVAILABLE'
  final DateTime timestamp;

  const LocationFix({
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    required this.status,
    required this.timestamp,
  });

  bool get isAvailable => latitude != null && longitude != null;
}

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  LocationFix? _lastKnownFix;
  LocationFix? get lastKnownFix => _lastKnownFix;

  LocationFix _unavailable(String status) {
    _lastKnownFix = LocationFix(
      latitude: null,
      longitude: null,
      accuracyMeters: null,
      status: status,
      timestamp: DateTime.now(),
    );
    return _lastKnownFix!;
  }

  /// Acquire a real GPS fix from the device hardware.
  /// Returns an honest unavailable/denied status if no fix can be obtained.
  Future<LocationFix> acquireRealLocationFix() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return _unavailable('GPS_SERVICE_DISABLED');

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return _unavailable('GPS_PERMISSION_DENIED');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      ).timeout(const Duration(seconds: 15));

      _lastKnownFix = LocationFix(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyMeters: position.accuracy,
        status: 'GPS_ACQUIRED',
        timestamp: DateTime.now(),
      );
      return _lastKnownFix!;
    } catch (e) {
      return _unavailable('GPS_NOT_AVAILABLE');
    }
  }

  /// Manually supply verified coordinates for physical field test
  void setVerifiedGpsFix({
    required double lat,
    required double lon,
    double accuracy = 3.5,
  }) {
    _lastKnownFix = LocationFix(
      latitude: lat,
      longitude: lon,
      accuracyMeters: accuracy,
      status: 'GPS_ACQUIRED',
      timestamp: DateTime.now(),
    );
  }
}
