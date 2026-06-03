import 'package:flutter/material.dart';

// Re-export GetX's BuildContext extension so widgets that only import this
// file still get `context.theme`, `context.textTheme`, `context.isDarkMode`,
// `context.mediaQuery`, `context.isTablet` etc. Importing it from a single
// source also prevents the "multiple extensions" ambiguity error when a file
// also imports `package:get/get.dart`.
export 'package:get/get_utils/src/extensions/context_extensions.dart';

/// Ergonomic shortcuts off BuildContext that GetX does not already provide.
/// Prefer `context.colors.primary` over `Theme.of(context).colorScheme.primary`.
extension ContextX on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;

  Size get screenSize => MediaQuery.of(this).size;
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
  EdgeInsets get viewPadding => MediaQuery.of(this).viewPadding;
  EdgeInsets get viewInsets => MediaQuery.of(this).viewInsets;

  void hideKeyboard() => FocusScope.of(this).unfocus();
}
