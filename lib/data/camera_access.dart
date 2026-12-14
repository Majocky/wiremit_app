import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

enum CameraPermission { granted, denied, permanentlyDenied, restricted }

/// Wraps the permission and camera plugins so screens and tests don't touch
/// them directly.
abstract class CameraAccess {
  /// Lists cameras. Empty on simulators without a camera.
  Future<List<CameraDescription>> cameras();
  Future<CameraPermission> status();

  /// Shows the system prompt (only call after explaining why).
  Future<CameraPermission> request();
  Future<void> openSettings();
}

class PluginCameraAccess implements CameraAccess {
  @override
  Future<List<CameraDescription>> cameras() async {
    try {
      return await availableCameras();
    } on CameraException {
      return const [];
    }
  }

  @override
  Future<CameraPermission> status() async => _map(await Permission.camera.status);

  @override
  Future<CameraPermission> request() async => _map(await Permission.camera.request());

  @override
  Future<void> openSettings() async {
    await openAppSettings();
  }

  CameraPermission _map(PermissionStatus s) {
    if (s.isGranted || s.isLimited) return CameraPermission.granted;
    if (s.isPermanentlyDenied) return CameraPermission.permanentlyDenied;
    if (s.isRestricted) return CameraPermission.restricted;
    return CameraPermission.denied;
  }
}
