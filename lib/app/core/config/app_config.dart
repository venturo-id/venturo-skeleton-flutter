import 'package:venturo_skeleton/app/core/config/flavor.dart';

/// Global RUNTIME configuration: base URL, mock toggle, timeouts. Values come
/// from the active [Flavor] plus `--dart-define`(-from-file) overrides
/// (`BASE_URL`, `USE_MOCK`). This is the single source of truth — never
/// hard-code a base URL or a `useMock` check anywhere else.
///
/// Flavor-level flags (app name, Firebase on/off, cert pins) live in
/// [FlavorConfig], not here.
class AppConfig {
  AppConfig._({
    required this.flavor,
    required this.baseUrl,
    required this.useMock,
    required this.mockLatency,
    required this.connectTimeout,
    required this.receiveTimeout,
    required this.enableNetworkLogs,
  });

  static late final AppConfig instance;

  final Flavor flavor;
  final String baseUrl;

  /// When true, repositories return local fake data instead of hitting the
  /// network. Set via env file (`"USE_MOCK": true`) or `--dart-define=USE_MOCK=true`.
  final bool useMock;

  /// Artificial delay applied to mock responses so loading/shimmer states are
  /// visible while developing against fake data.
  final Duration mockLatency;

  final Duration connectTimeout;
  final Duration receiveTimeout;

  /// Verbose network logs (request/response/error). Off in prod.
  final bool enableNetworkLogs;

  bool get isProd => flavor == Flavor.prod;

  /// Builds config from the flavor + --dart-define overrides. Call once from
  /// `bootstrap()` (after [FlavorConfig.init]) before runApp.
  static AppConfig init(Flavor flavor) {
    const useMock = bool.fromEnvironment('USE_MOCK', defaultValue: false);
    const baseUrlOverride = String.fromEnvironment(
      'BASE_URL',
      defaultValue: '',
    );

    instance = AppConfig._(
      flavor: flavor,
      baseUrl: baseUrlOverride.isNotEmpty
          ? baseUrlOverride
          : _defaultBaseUrl(flavor),
      useMock: useMock,
      mockLatency: const Duration(milliseconds: 700),
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      enableNetworkLogs: flavor != Flavor.prod,
    );
    return instance;
  }

  // dummyjson.com is the free fake REST API used for the demo. Point each flavor
  // at its real backend here (or override per-build via BASE_URL in env files).
  static String _defaultBaseUrl(Flavor flavor) => switch (flavor) {
    Flavor.dev => 'https://dummyjson.com',
    Flavor.staging => 'https://dummyjson.com',
    Flavor.prod => 'https://dummyjson.com',
  };
}
