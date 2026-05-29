import 'package:flutter/material.dart';

/// Pull-to-refresh that shows the Cupertino indicator on iOS and the Material
/// one on Android. [child] must be a scrollable (ListView, GridView, etc.).
class AdaptiveRefresh extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;

  const AdaptiveRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator.adaptive(onRefresh: onRefresh, child: child);
  }
}
