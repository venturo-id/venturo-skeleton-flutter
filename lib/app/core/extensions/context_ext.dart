import 'package:flutter/material.dart';

/// Ergonomic shortcuts off BuildContext. Prefer `context.textTheme.titleLarge`
/// over `Theme.of(context).textTheme.titleLarge`.
extension ContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => theme.textTheme;
  ColorScheme get colors => theme.colorScheme;

  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get screenSize => mediaQuery.size;
  double get screenWidth => mediaQuery.size.width;
  double get screenHeight => mediaQuery.size.height;
  EdgeInsets get viewPadding => mediaQuery.viewPadding;
  EdgeInsets get viewInsets => mediaQuery.viewInsets;

  bool get isDarkMode => theme.brightness == Brightness.dark;
  bool get isTablet => mediaQuery.size.shortestSide >= 600;

  void hideKeyboard() => FocusScope.of(this).unfocus();
}
