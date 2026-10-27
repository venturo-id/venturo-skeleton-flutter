#!/usr/bin/env bash
# Fails when Dart code this branch changes breaks a structural threshold of the
# Kinerja review (function 50 lines incl. blank lines and comments, complexity
# 10, nesting 4, parameters 5, file 800 / widget file 300, magic values). The
# check is thresholds.py from the venturo-kinerja plugin, the same counter the
# review uses; it only reports functions and literals on the changed lines, and
# the file length of a file with any changed line.
#
# Usage: scripts/check-thresholds.sh [--plugin DIR] [BASE]
#   DIR is plugins/venturo-kinerja of a venturo-claude checkout. Defaults to
#   $KINERJA_PLUGIN_DIR, then the plugin installed by Claude Code.
set -euo pipefail

plugin="${KINERJA_PLUGIN_DIR:-}"
if [ "${1:-}" = "--plugin" ]; then
  plugin="${2:?--plugin needs a directory}"
  shift 2
fi
if [ -z "$plugin" ]; then
  installed="$HOME/.claude/plugins/marketplaces/venturo-tools/plugins/venturo-kinerja"
  cached="$(ls -d "$HOME"/.claude/plugins/cache/venturo-tools/venturo-kinerja/*/ 2>/dev/null | sort | tail -n 1 || true)"
  for candidate in "$installed" "${cached%/}"; do
    if [ -n "$candidate" ] && [ -f "$candidate/scripts/thresholds.py" ]; then
      plugin="$candidate"
      break
    fi
  done
fi
script="${plugin:-<none>}/scripts/thresholds.py"
if [ ! -f "$script" ]; then
  echo "check-thresholds: thresholds.py not found ($script)." >&2
  echo "  Install the venturo-kinerja plugin, or set KINERJA_PLUGIN_DIR=<venturo-claude>/plugins/venturo-kinerja." >&2
  exit 2
fi

here="$(dirname "$0")"
changed="$("$here/changed-files.sh" "$@")"
merge_base="$("$here/changed-files.sh" --merge-base "$@")"

# Line ranges added or changed since the merge base, as "a-b,c-d".
changed_ranges() {
  git diff -U0 "$merge_base" -- "$1" \
    | sed -nE 's/^@@ -[0-9,]+ \+([0-9]+)(,([0-9]+))? @@.*/\1 \3/p' \
    | awk '{ n = ($2 == "") ? 1 : $2; if (n > 0) printf "%s%d-%d", (k++ ? "," : ""), $1, $1 + n - 1 }'
}

targets=()
while IFS= read -r file; do
  case "$file" in
    *.dart) ;;
    *) continue ;;
  esac
  case "$file" in
    lib/firebase_options*.dart | *.g.dart | *.freezed.dart) continue ;; # generated
  esac
  [ -f "$file" ] || continue # deleted
  if git cat-file -e "$merge_base:$file" 2>/dev/null; then
    ranges="$(changed_ranges "$file")"
    [ -n "$ranges" ] || continue # only deletions
    targets+=("$file:$ranges")
  else
    targets+=("$file") # new file: every line counts
  fi
done <<<"$changed"

if [ ${#targets[@]} -eq 0 ]; then
  echo "check-thresholds: no Dart code changed"
  exit 0
fi

report="$(mktemp)"
trap 'rm -f "$report"' EXIT
python3 "$script" "${targets[@]}" >"$report"

python3 - "$report" "$PWD" <<'PY'
import json
import os
import sys

report, root = sys.argv[1], sys.argv[2]
with open(report, encoding="utf-8") as fh:
    files = json.load(fh)["files"]
violations = [v for f in files for v in f["violations"]]
for v in violations:
    where = "%s:%d" % (os.path.relpath(v["file"], root), v["line"])
    symbol = " %s" % v["symbol"] if v.get("symbol") else ""
    print("  %s [%s]%s: %s" % (where, v["category"], symbol, v["detail"]), file=sys.stderr)
if violations:
    print("check-thresholds: %d violation(s) in %d changed Dart file(s)" % (len(violations), len(files)),
          file=sys.stderr)
    sys.exit(1)
print("check-thresholds: ok (%d Dart file(s))" % len(files))
PY
