import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';

/// Platform-correct spinner: CupertinoActivityIndicator on iOS, a thin
/// CircularProgressIndicator on Android.
class AdaptiveLoader extends StatelessWidget {
  final double size;
  final Color? color;
  final double strokeWidth;

  const AdaptiveLoader({
    super.key,
    this.size = 24,
    this.color,
    this.strokeWidth = 2.5,
  });

  @override
  Widget build(BuildContext context) {
    if (AppPlatform.isCupertino) {
      return CupertinoActivityIndicator(radius: size / 2, color: color);
    }
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        valueColor: color != null
            ? AlwaysStoppedAnimation<Color>(color!)
            : null,
      ),
    );
  }
}
