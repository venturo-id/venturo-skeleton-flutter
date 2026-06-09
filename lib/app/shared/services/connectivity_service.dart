import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/utils/logger.dart';

/// Wraps connectivity_plus and exposes reactive online/offline state.
///
/// Registered as a permanent [GetxService] in bootstrap so every feature
/// can react without setting up its own stream subscription.
class ConnectivityService extends GetxService {
  final RxBool isOnline = true.obs;
  final Rx<ConnectivityResult> currentResult =
      ConnectivityResult.none.obs;

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Future<void> init() async {
    try {
      final initial = await Connectivity().checkConnectivity();
      _applyResults(initial);
    } catch (e, s) {
      AppLogger.e(
        'ConnectivityService init failed',
        tag: 'CONN',
        error: e,
        stackTrace: s,
      );
    }

    try {
      _subscription = Connectivity().onConnectivityChanged.listen(
        _applyResults,
        onError: (Object e, StackTrace s) {
          AppLogger.e(
            'ConnectivityService stream error',
            tag: 'CONN',
            error: e,
            stackTrace: s,
          );
        },
      );
    } catch (e, s) {
      AppLogger.e(
        'ConnectivityService subscription failed',
        tag: 'CONN',
        error: e,
        stackTrace: s,
      );
    }
  }

  void _applyResults(List<ConnectivityResult> results) {
    // connectivity_plus guarantees the list is never empty; none signals offline.
    final first = results.first;
    currentResult.value = first;
    isOnline.value = results.any(
      (r) =>
          r == ConnectivityResult.wifi ||
          r == ConnectivityResult.mobile ||
          r == ConnectivityResult.ethernet ||
          r == ConnectivityResult.vpn,
    );
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
