/// Build flavor. Selected by the entry point (`lib/main_<flavor>.dart`) and the
/// native `--flavor` argument. See docs/FLAVORS.md.
enum Flavor { dev, staging, prod }

/// Per-flavor, compile-time-ish configuration that is NOT a secret and NOT
/// overridable at runtime (unlike [AppConfig], which reads --dart-define values).
/// This is the single source of truth for "what flavor am I and what is turned
/// on for it" — app name, whether Firebase/Analytics are active, cert pins.
class FlavorConfig {
  final Flavor flavor;
  final String appName;

  /// Master switch for Firebase (Crashlytics + Analytics core). Keep OFF for
  /// dev so the app runs without any Firebase project configured.
  final bool enableFirebase;

  /// Whether Analytics collection is on (only meaningful if [enableFirebase]).
  final bool enableAnalytics;

  /// SHA-256 fingerprints to pin for this flavor's API. Empty = pinning off.
  /// Fill per environment to enable (see CertificatePinning / docs/SECURITY.md).
  final List<String> certificateSha256;

  const FlavorConfig._({
    required this.flavor,
    required this.appName,
    required this.enableFirebase,
    required this.enableAnalytics,
    required this.certificateSha256,
  });

  static late FlavorConfig instance;

  bool get isProd => flavor == Flavor.prod;
  String get shortName => flavor.name;

  /// Call once from `bootstrap()` before runApp.
  static FlavorConfig init(Flavor flavor) {
    instance = switch (flavor) {
      Flavor.dev => const FlavorConfig._(
        flavor: Flavor.dev,
        appName: 'Venturo Dev',
        enableFirebase: false,
        enableAnalytics: false,
        certificateSha256: <String>[],
      ),
      Flavor.staging => const FlavorConfig._(
        flavor: Flavor.staging,
        appName: 'Venturo Staging',
        enableFirebase: true,
        enableAnalytics: true,
        certificateSha256: <String>[],
      ),
      Flavor.prod => const FlavorConfig._(
        flavor: Flavor.prod,
        appName: 'Venturo',
        enableFirebase: true,
        enableAnalytics: true,
        certificateSha256: <String>[],
      ),
    };
    return instance;
  }
}
