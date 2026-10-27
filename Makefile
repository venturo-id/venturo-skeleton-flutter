.PHONY: help get firebase-stub analyze format format-check test thresholds check-changelog check-doc-sync check hooks

# fvm when installed (the SDK version is pinned in .fvmrc), else the flutter/dart
# on PATH. Override with e.g. `make check FLUTTER=/path/to/flutter/bin/flutter`.
FLUTTER ?= $(shell command -v fvm >/dev/null 2>&1 && echo "fvm flutter" || echo flutter)
DART ?= $(shell command -v fvm >/dev/null 2>&1 && echo "fvm dart" || echo dart)
export FLUTTER DART

# The branch a change is compared with by format-check, thresholds,
# check-changelog and check-doc-sync: `git config kinerja.base`, then the
# remote's default branch, then origin/production (scripts/changed-files.sh).
# CI passes the PR's base, e.g. `make check BASE=origin/production`.
BASE ?=
export BASE

help:
	@echo "  make get              - flutter pub get"
	@echo "  make analyze          - flutter analyze (infos fail only in changed files)"
	@echo "  make format           - dart format lib test"
	@echo "  make format-check     - fail when a changed Dart file is not formatted"
	@echo "  make test             - flutter test"
	@echo "  make thresholds       - Kinerja structural thresholds on changed Dart lines (thresholds.py)"
	@echo "  make check-changelog  - fail when lib/ or pubspec.yaml changed without CHANGELOG.md"
	@echo "  make check-doc-sync   - fail when the API contract changed without docs/api/"
	@echo "  make check            - all of the above (what CI runs)"
	@echo "  make hooks            - use .githooks (commit message format of the Kinerja review)"

get:
	@$(FLUTTER) pub get

# lib/bootstrap.dart imports the gitignored lib/firebase_options.dart.
firebase-stub:
	@scripts/firebase-options-stub.sh

analyze: firebase-stub
	@scripts/check-analyze.sh

format:
	@$(DART) format lib test

format-check:
	@scripts/check-format.sh

test:
	@$(FLUTTER) test

# KINERJA_PLUGIN_DIR=<venturo-claude>/plugins/venturo-kinerja when the plugin
# is not installed in Claude Code.
thresholds:
	@scripts/check-thresholds.sh

check-changelog:
	@scripts/check-changelog.sh

check-doc-sync:
	@scripts/check-doc-sync.sh

check: get analyze format-check test thresholds check-changelog check-doc-sync
	@echo "✅ All checks passed"

hooks:
	@git config core.hooksPath .githooks
	@echo "✅ Git hooks enabled (.githooks)"
