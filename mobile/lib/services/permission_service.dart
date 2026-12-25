import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

enum AppPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  restricted,
}

/// Robust Permission Service for Android & Cross-Platform
class PermissionService {
  static final PermissionService _instance = PermissionService._internal();
  factory PermissionService() => _instance;
  PermissionService._internal();

  /// Check all mandatory inspection permissions
  Future<Map<Permission, AppPermissionStatus>> checkInspectionPermissions() async {
    if (kIsWeb) {
      return {
        Permission.camera: AppPermissionStatus.granted,
        Permission.location: AppPermissionStatus.granted,
        Permission.notification: AppPermissionStatus.granted,
      };
    }

    final cameraStatus = await Permission.camera.status;
    final locationStatus = await Permission.locationWhenInUse.status;
    final notificationStatus = await Permission.notification.status;

    return {
      Permission.camera: _mapStatus(cameraStatus),
      Permission.location: _mapStatus(locationStatus),
      Permission.notification: _mapStatus(notificationStatus),
    };
  }

  /// Request all mandatory permissions
  Future<Map<Permission, AppPermissionStatus>> requestInspectionPermissions() async {
    if (kIsWeb) {
      return {
        Permission.camera: AppPermissionStatus.granted,
        Permission.location: AppPermissionStatus.granted,
        Permission.notification: AppPermissionStatus.granted,
      };
    }

    final statuses = await [
      Permission.camera,
      Permission.locationWhenInUse,
      Permission.notification,
    ].request();

    return {
      Permission.camera: _mapStatus(statuses[Permission.camera] ?? PermissionStatus.denied),
      Permission.location: _mapStatus(statuses[Permission.locationWhenInUse] ?? PermissionStatus.denied),
      Permission.notification: _mapStatus(statuses[Permission.notification] ?? PermissionStatus.denied),
    };
  }

  /// Open OS app settings when permanently denied
  Future<bool> openSettings() async {
    return await openAppSettings();
  }

  AppPermissionStatus _mapStatus(PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return AppPermissionStatus.granted;
    } else if (status.isPermanentlyDenied) {
      return AppPermissionStatus.permanentlyDenied;
    } else if (status.isRestricted) {
      return AppPermissionStatus.restricted;
    } else {
      return AppPermissionStatus.denied;
    }
  }
}
