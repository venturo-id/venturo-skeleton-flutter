# Changelog

Semua perubahan penting di repo ini dicatat di sini. Formatnya mengikuti
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Setiap PR yang mengubah
kode Dart di `lib/` atau `pubspec.yaml` menambah entri di `## [Unreleased]`
(dicek `make check-changelog`).

## [Unreleased]

### Added

- `make check` (pub get + analyze + format-check + test + thresholds + check-changelog +
  check-doc-sync), `make hooks`, dan target per langkah di `Makefile`. `BASE` diambil dari
  `git config kinerja.base`, lalu `origin/HEAD`, lalu `origin/production`.
- `scripts/check-thresholds.sh`: menjalankan `thresholds.py` dari plugin `venturo-kinerja`
  (penghitung ambang struktur review Kinerja) pada baris Dart yang berubah; gagal bila ada
  pelanggaran. Path plugin dari `--plugin`, `KINERJA_PLUGIN_DIR`, atau instalasi Claude Code.
- `scripts/check-analyze.sh` (error/warning `flutter analyze` gagal di seluruh repo, info hanya di
  file yang berubah) dan `scripts/check-format.sh` (`dart format` pada file yang berubah).
- `scripts/check-changelog.sh` dan `scripts/check-doc-sync.sh`: perubahan `ApiConstants`,
  provider, model, atau pemanggilan endpoint/`fromJson`/`toJson` wajib membawa update
  `docs/api/` dengan penanda `**Last Updated:**` baru.
- `docs/api/` (kontrak API sisi klien: `auth.md`, `products.md`).
- `scripts/firebase-options-stub.sh`: placeholder `lib/firebase_options.dart` bila file asli
  (gitignored) tidak ada, supaya `flutter analyze` jalan di clone baru dan CI.
- `.githooks/commit-msg`: format Conventional Commit dan kode issue Space `[KODE-123]`, sama
  dengan gate review Kinerja.
- CI GitHub Actions (`.github/workflows/ci.yml`) untuk pull request ke `production`: Flutter
  dari `.fvmrc`, batas 200 baris `CLAUDE.md`, lalu langkah `make check`; `thresholds.py`
  diambil dari `venturo-id/venturo-claude` yang dipin ke `5bd53d3`.
- Template pull request (`.github/pull_request_template.md`).
- `.claude/rules/` per folder: modul, controller, lapisan data, view, bootstrap, test, dan
  dokumen API.
- `.claude/settings.json` (marketplace `venturo-tools`, plugin `venturo-kinerja` dan mod
  `venturo-kinerja-hud`) dan `.claude/venturo-kinerja.json` (`"mode": "enforce"`).
- Test: `ApiResult`, `BaseRepository.guard`, `BaseController` (`runGuarded`, `runAction`,
  `ViewStatus`), `ProductsController` dengan repository palsu, dan widget test alur login.

### Changed

- `analysis_options.yaml`: `avoid_print` dan `use_build_context_synchronously` bernilai error;
  lint `unawaited_futures` diaktifkan.
- `CLAUDE.md` ditulis ulang (71 → 118 baris, bahasa Indonesia): perintah, konvensi, gotcha,
  larangan, standar review Kinerja, dan delegasi sub-agent. Ringkasan arsitektur dan daftar
  dokumen dihapus (ada di `docs/`), aturan per folder dipindah ke `.claude/rules/`, kredensial
  demo cukup di README.
- `.gitignore`: `.claude/settings.json`, `.claude/venturo-kinerja.json`, dan `.claude/rules/`
  ikut di-commit; state lokal `.claude/` lainnya tetap diabaikan.

### Removed

- `test/widget_test.dart` (`expect(1 + 1, 2)`).
