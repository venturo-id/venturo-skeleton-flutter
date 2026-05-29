import 'package:flutter/widgets.dart';

/// A single choice rendered by `SelectionBottomSheet`. Generic over the value
/// type so you can bind options to ids, enums, or whole models.
@immutable
class SelectOption<T> {
  final T value;
  final String label;
  final String? subtitle;
  final IconData? icon;
  final String? imageUrl;
  final bool enabled;

  const SelectOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
    this.imageUrl,
    this.enabled = true,
  });

  /// Equality is by [value] so selection comparison works regardless of label.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SelectOption<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;
}
