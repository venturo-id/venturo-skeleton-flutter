import 'dart:async';
import 'package:flutter/foundation.dart';

/// Delays an action until the user stops triggering it — used for search
/// fields so we don't fire a request on every keystroke. Remember to call
/// [dispose] in the controller's `onClose`.
class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({this.delay = const Duration(milliseconds: 400)});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void cancel() => _timer?.cancel();

  void dispose() => _timer?.cancel();
}
