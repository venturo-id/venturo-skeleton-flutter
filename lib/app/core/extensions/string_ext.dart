extension StringX on String {
  String get capitalizeFirst =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  String get capitalizeWords =>
      split(' ').map((w) => w.capitalizeFirst).join(' ');

  /// dummyjson category slugs look like `smartphones` or `home-decoration`.
  String get titleizeSlug =>
      replaceAll('-', ' ').replaceAll('_', ' ').capitalizeWords;

  bool get isValidEmail =>
      RegExp(r'^[\w.+-]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(trim());

  String ellipsize(int max) =>
      length <= max ? this : '${substring(0, max).trimRight()}…';

  String? get nullIfBlank => trim().isEmpty ? null : this;
}

extension NullableStringX on String? {
  bool get isNullOrBlank => this == null || this!.trim().isEmpty;
  bool get isNotNullOrBlank => !isNullOrBlank;
  String orEmpty() => this ?? '';
}
