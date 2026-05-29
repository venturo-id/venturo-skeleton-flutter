import 'dart:io' show HttpClient;

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:venturo_skeleton/app/core/utils/logger.dart';

/// Optional SHA-256 certificate pinning for the app's [Dio] instance — defense
/// in depth against man-in-the-middle attacks (e.g. a user-installed proxy CA).
///
/// This is OPT-IN: pass the leaf (or intermediate) certificate fingerprints you
/// trust via `allowedSha256`. An empty list disables pinning entirely, so the
/// skeleton ships safe-by-default and teams enable it when they own the server.
///
/// How to obtain a server's SHA-256 fingerprint (DER, lowercase hex, no colons):
/// ```sh
/// openssl s_client -connect api.example.com:443 -servername api.example.com \
///   < /dev/null 2>/dev/null \
///   | openssl x509 -outform DER \
///   | openssl dgst -sha256
/// ```
/// Either form is accepted — `AB:CD:..` or `abcd..` — it is normalised before
/// comparison. Pin at least two certs (current + backup/next) so a routine
/// certificate rotation does not brick the app; rotate the pin set via an app
/// update before the old cert expires.
///
/// Note: pinning is skipped on web ([kIsWeb]) where the platform manages TLS.
class CertificatePinning {
  CertificatePinning._();

  /// Installs a pinning [HttpClient] on [dio]. No-op when [allowedSha256] is
  /// empty or when running on the web.
  static void apply(Dio dio, {required List<String> allowedSha256}) {
    if (kIsWeb || allowedSha256.isEmpty) {
      AppLogger.d('Certificate pinning disabled', tag: 'PIN');
      return;
    }

    final normalized = allowedSha256
        .map((e) => e.toLowerCase().replaceAll(':', ''))
        .toSet();

    dio.httpClientAdapter = IOHttpClientAdapter()
      ..createHttpClient = () {
        final client = HttpClient();
        client.badCertificateCallback = (cert, host, port) {
          final fingerprint = sha256.convert(cert.der).toString();
          final trusted = normalized.contains(fingerprint.toLowerCase());
          if (!trusted) {
            AppLogger.w(
              'Rejected unpinned certificate for $host:$port ($fingerprint)',
              tag: 'PIN',
            );
          }
          return trusted;
        };
        return client;
      };

    AppLogger.d(
      'Certificate pinning enabled (${normalized.length} fingerprint(s))',
      tag: 'PIN',
    );
  }
}
