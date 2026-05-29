import 'package:flutter/widgets.dart';

/// Reusable form validators. Compose them with [Validators.compose] inside
/// `TextFormField.validator`. Keep validation logic here, not inline in views.
class Validators {
  Validators._();

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final ok = RegExp(
      r'^[\w.+-]+@([\w-]+\.)+[\w-]{2,}$',
    ).hasMatch(value.trim());
    return ok ? null : 'Enter a valid email address';
  }

  static String? minLength(
    String? value,
    int min, {
    String field = 'This field',
  }) {
    if (value == null || value.length < min) {
      return '$field must be at least $min characters';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? Function(String?) match(
    String Function() other, {
    String message = 'Values do not match',
  }) {
    return (value) => value == other() ? null : message;
  }

  /// Runs validators in order and returns the first error (or null).
  static FormFieldValidator<String> compose(
    List<FormFieldValidator<String>> validators,
  ) {
    return (value) {
      for (final validator in validators) {
        final result = validator(value);
        if (result != null) return result;
      }
      return null;
    };
  }
}
