import 'package:flutter/services.dart';

/// Fire-and-forget haptic wrappers around [HapticFeedback].
///
/// Registered as a permanent Get singleton. Callers never deal with async
/// sequencing or platform errors — all methods are void and never throw.
class HapticService {
  void light() => HapticFeedback.lightImpact();
  void medium() => HapticFeedback.mediumImpact();
  void heavy() => HapticFeedback.heavyImpact();
  void selection() => HapticFeedback.selectionClick();

  /// Conveys a positive outcome: a soft tap followed by a medium tap.
  void success() {
    HapticFeedback.lightImpact();
    Future<void>.delayed(const Duration(milliseconds: 200)).then(
      (_) => HapticFeedback.mediumImpact(),
    );
  }

  /// Conveys a negative outcome: two strong taps in quick succession.
  void error() {
    HapticFeedback.heavyImpact();
    Future<void>.delayed(const Duration(milliseconds: 200)).then(
      (_) => HapticFeedback.heavyImpact(),
    );
  }
}
