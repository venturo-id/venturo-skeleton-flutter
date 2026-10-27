#!/usr/bin/env bash
# Writes a placeholder lib/firebase_options.dart when the real one is absent.
# The real file is gitignored (it embeds API keys; see docs/FIREBASE.md), but
# lib/bootstrap.dart imports it, so `flutter analyze` needs the file to exist.
# With the placeholder, bootstrap skips Firebase for the prod flavor.
set -euo pipefail

target="lib/firebase_options.dart"
if [ -f "$target" ]; then
  echo "firebase-options-stub: $target exists, left as is"
  exit 0
fi

cat >"$target" <<'DART'
// Placeholder from scripts/firebase-options-stub.sh. Replace it with the
// output of `flutterfire configure` (docs/FIREBASE.md).
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform =>
      throw UnsupportedError('Firebase is not configured for prod');
}
DART
echo "firebase-options-stub: wrote $target"
