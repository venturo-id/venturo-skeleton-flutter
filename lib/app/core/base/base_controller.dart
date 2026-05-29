import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/network/api_exception.dart';
import 'package:venturo_skeleton/app/core/network/api_result.dart';
import 'package:venturo_skeleton/app/core/state/view_state.dart';

/// Base class for EVERY controller in the app. It owns the page-level
/// [ViewStatus] and gives you [runGuarded] so controllers never write the same
/// loading/try/catch boilerplate. See docs/PATTERNS.md and docs/ADD_FEATURE.md.
abstract class BaseController extends GetxController {
  final Rx<ViewStatus> status = ViewStatus.idle.obs;
  final RxString errorMessage = ''.obs;

  bool get isLoading => status.value == ViewStatus.loading;
  bool get isBusy => _busy.value;
  final RxBool _busy = false.obs; // for inline actions (button spinners)

  void setIdle() => status.value = ViewStatus.idle;

  void setLoading() {
    errorMessage.value = '';
    status.value = ViewStatus.loading;
  }

  void setSuccess() => status.value = ViewStatus.success;
  void setEmpty() => status.value = ViewStatus.empty;

  void setError(String message) {
    errorMessage.value = message;
    status.value = ViewStatus.error;
  }

  /// Runs a repository call and drives the PAGE status automatically.
  ///
  /// Use this for the primary data load of a screen. It sets loading ->
  /// success/empty/error for you and returns the data (or null on failure).
  ///
  /// ```dart
  /// Future<void> loadProducts() => runGuarded(
  ///   () => _repo.getProducts(),
  ///   isEmpty: (data) => data.items.isEmpty,
  ///   onSuccess: (data) => products.assignAll(data.items),
  /// );
  /// ```
  Future<T?> runGuarded<T>(
    Future<ApiResult<T>> Function() task, {
    bool showLoading = true,
    bool Function(T data)? isEmpty,
    void Function(T data)? onSuccess,
    void Function(ApiException error)? onError,
  }) async {
    if (showLoading) setLoading();
    final result = await task();
    return result.fold(
      (data) {
        if (isEmpty?.call(data) ?? false) {
          setEmpty();
        } else {
          setSuccess();
        }
        onSuccess?.call(data);
        return data;
      },
      (error) {
        setError(error.message);
        onError?.call(error);
        return null;
      },
    );
  }

  /// Runs a side-effect action (submit, delete, toggle...) WITHOUT touching the
  /// page status. Toggles [isBusy] for button spinners and returns success.
  ///
  /// ```dart
  /// final ok = await runAction(
  ///   () => _repo.login(user, pass),
  ///   onSuccess: (_) => Get.offAllNamed(Routes.home),
  ///   onError: (e) => AppSnackbar.error(e.message),
  /// );
  /// ```
  Future<bool> runAction<T>(
    Future<ApiResult<T>> Function() task, {
    void Function(T data)? onSuccess,
    void Function(ApiException error)? onError,
  }) async {
    if (_busy.value) return false; // guard against double taps
    _busy.value = true;
    try {
      final result = await task();
      return result.fold(
        (data) {
          onSuccess?.call(data);
          return true;
        },
        (error) {
          onError?.call(error);
          return false;
        },
      );
    } finally {
      _busy.value = false;
    }
  }
}
