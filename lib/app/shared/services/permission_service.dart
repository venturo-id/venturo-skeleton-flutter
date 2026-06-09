import 'package:permission_handler/permission_handler.dart';
import 'package:venturo_skeleton/app/core/utils/logger.dart';

/// Thin async helpers around permission_handler. Stateless — registered as a
/// permanent Get singleton so callers just `Get.find<PermissionService>()`.
///
/// All methods return false rather than throw; the UI decides whether to call
/// [openSettingsIfNeeded] and prompt the user to fix permanent denial.
class PermissionService {
  /// Checks [permission] status and requests it if not yet granted.
  ///
  /// Returns true only when the permission is granted (or limited on iOS photos).
  /// Returns false when permanently denied — caller should show "open settings" UI.
  Future<bool> ensure(Permission permission) async {
    try {
      var status = await permission.status;
      AppLogger.d('Permission $permission: $status', tag: 'PERM');

      if (status.isGranted || status.isLimited) return true;

      if (status.isPermanentlyDenied) {
        AppLogger.w(
          'Permission $permission is permanently denied',
          tag: 'PERM',
        );
        return false;
      }

      status = await permission.request();
      AppLogger.d('Permission $permission after request: $status', tag: 'PERM');
      return status.isGranted || status.isLimited;
    } catch (e, s) {
      AppLogger.e(
        'ensure permission failed',
        tag: 'PERM',
        error: e,
        stackTrace: s,
      );
      return false;
    }
  }

  /// Opens the app settings page when [permission] is permanently denied, so the
  /// user can manually grant it. Returns the result of [openAppSettings].
  Future<bool> openSettingsIfNeeded(Permission permission) async {
    try {
      final isPermanent = (await permission.status).isPermanentlyDenied;
      if (!isPermanent) return false;
      return openAppSettings();
    } catch (e, s) {
      AppLogger.e(
        'openSettingsIfNeeded failed',
        tag: 'PERM',
        error: e,
        stackTrace: s,
      );
      return false;
    }
  }

  Future<bool> ensureCamera() => ensure(Permission.camera);
  Future<bool> ensurePhotos() => ensure(Permission.photos);
  Future<bool> ensureLocationWhenInUse() =>
      ensure(Permission.locationWhenInUse);
  Future<bool> ensureNotifications() => ensure(Permission.notification);
}
