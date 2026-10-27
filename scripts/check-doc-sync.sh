#!/usr/bin/env bash
# Fails when the branch changes the client side of the API contract without
# docs/api/, and when a changed contract document keeps its old
# "**Last Updated:**" line. The client side of the contract is:
#   lib/app/core/constants/api_constants.dart   (endpoint paths)
#   lib/**/providers/**, lib/**/models/**        (calls, request/response fields)
#   any other lib/ file whose added or removed lines call an endpoint
#   (ApiConstants.) or parse a payload (fromJson / toJson)
# Tests do not count. A change that leaves the contract as it is (a pure
# refactor) runs with DOC_SYNC_SKIP=1; CI sets it from the PR label
# "no-doc-change".
#
# Usage: scripts/check-doc-sync.sh [BASE]
set -euo pipefail

if [ "${DOC_SYNC_SKIP:-}" = "1" ] || [ "${DOC_SYNC_SKIP:-}" = "true" ]; then
  echo "check-doc-sync: skipped (DOC_SYNC_SKIP)"
  exit 0
fi

here="$(dirname "$0")"
changed="$("$here/changed-files.sh" "$@")"
merge_base="$("$here/changed-files.sh" --merge-base "$@")"

# True when the file's added or removed lines touch an endpoint or a payload.
touches_payload() {
  if git cat-file -e "$merge_base:$1" 2>/dev/null; then
    git diff -U0 "$merge_base" -- "$1" | grep -E '^[+-][^+-]' \
      | grep -qE 'ApiConstants\.|fromJson|toJson'
  else
    grep -qE 'ApiConstants\.|fromJson|toJson' "$1" 2>/dev/null
  fi
}

surface=()
while IFS= read -r file; do
  case "$file" in
    lib/*.dart) ;;
    *) continue ;;
  esac
  case "$file" in
    lib/firebase_options*.dart) continue ;;
    lib/app/core/constants/api_constants.dart | lib/*/providers/* | lib/*/models/*)
      surface+=("$file") ;;
    *) touches_payload "$file" && surface+=("$file") ;;
  esac
done <<<"$changed"

missing=()
if [ ${#surface[@]} -gt 0 ] && ! grep -qE '^docs/api/.+\.md$' <<<"$changed"; then
  missing=("${surface[@]}")
fi

stale=()
while IFS= read -r doc; do
  if [ -z "$doc" ] || [ ! -f "$doc" ] || [ "$doc" = "docs/api/README.md" ]; then
    continue
  fi
  if git cat-file -e "$merge_base:$doc" 2>/dev/null; then
    git diff "$merge_base" -- "$doc" | grep -q '^+\*\*Last Updated:\*\*' || stale+=("$doc")
  else
    grep -q '^\*\*Last Updated:\*\*' "$doc" || stale+=("$doc")
  fi
done < <(grep -E '^docs/api/.*\.md$' <<<"$changed" || true)

if [ ${#missing[@]} -gt 0 ]; then
  echo "check-doc-sync: API contract changed without an update in docs/api/:" >&2
  printf '  %s\n' "${missing[@]}" >&2
fi
if [ ${#stale[@]} -gt 0 ]; then
  echo "check-doc-sync: contract changed but its '**Last Updated:**' line was not updated:" >&2
  printf '  %s\n' "${stale[@]}" >&2
fi
if [ ${#missing[@]} -gt 0 ] || [ ${#stale[@]} -gt 0 ]; then
  echo "See .claude/rules/api-docs.md. A pure refactor that leaves the contract as is: DOC_SYNC_SKIP=1 (PR label no-doc-change)." >&2
  exit 1
fi

echo "check-doc-sync: ok"
