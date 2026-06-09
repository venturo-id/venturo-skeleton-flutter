import 'package:flutter/widgets.dart';

/// One row in the Feature Gallery index. Static metadata only — no runtime state.
class FeatureEntry {
  final String title;
  final String description;
  final IconData icon;
  final String route;
  final String? badge;

  const FeatureEntry({
    required this.title,
    required this.description,
    required this.icon,
    required this.route,
    this.badge,
  });
}
