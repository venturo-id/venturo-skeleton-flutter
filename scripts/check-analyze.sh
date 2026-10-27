#!/usr/bin/env bash
# `flutter analyze` on the whole repo. Errors and warnings fail anywhere;
# infos (lints such as unawaited_futures) fail only in the Dart files this
# branch changes, because older files still carry a small lint backlog.
#
# Usage: scripts/check-analyze.sh [BASE]     (FLUTTER overrides the command)
set -euo pipefail

flutter="${FLUTTER:-flutter}"
out="$(mktemp)"
trap 'rm -f "$out"' EXIT

rc=0
# shellcheck disable=SC2086 # FLUTTER may be "fvm flutter"
$flutter analyze --no-fatal-infos >"$out" 2>&1 || rc=$?
grep -E ' • ' "$out" || true
if [ "$rc" -ne 0 ]; then
  echo "check-analyze: flutter analyze found errors or warnings" >&2
  exit "$rc"
fi

changed="$("$(dirname "$0")/changed-files.sh" "$@")"
patterns=()
while IFS= read -r file; do
  case "$file" in
    *.dart) patterns+=(-e " • $file:") ;;
  esac
done <<<"$changed"

hits=""
if [ ${#patterns[@]} -gt 0 ]; then
  hits="$(grep -F "${patterns[@]}" "$out" || true)"
fi

if [ -n "$hits" ]; then
  echo "check-analyze: lint issues in files this branch changes:" >&2
  echo "$hits" >&2
  exit 1
fi
echo "check-analyze: ok"
