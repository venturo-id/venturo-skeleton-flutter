# CLAUDE.md

Arsitektur: `docs/ARCHITECTURE.md`; aturan lengkap: `docs/PATTERNS.md`; kontrak API sisi klien: `docs/api/`.
Aturan per folder (modul, controller, lapisan data, view, bootstrap, test, dokumen API) dimuat dari `.claude/rules/`.

## Perintah

```bash
make check BASE=origin/<branch-tujuan>   # pub get + analyze + format-check + test + thresholds + check-changelog + check-doc-sync (sama dengan CI)
make analyze                             # flutter analyze; error/warning gagal di mana pun, info hanya di file yang berubah
make test                                # flutter test
make thresholds                          # ambang struktur Kinerja (thresholds.py) pada baris Dart yang berubah
make format                              # dart format lib test
make hooks                               # sekali per clone: pasang .githooks/commit-msg
flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
```

`make` memakai `fvm flutter` bila FVM terpasang (versi di `.fvmrc`), selain itu `flutter` di PATH.
`BASE` default `git config kinerja.base`, lalu `origin/HEAD`, lalu `origin/production`; di project
turunan set sekali: `git config kinerja.base origin/<branch-tujuan>`. `make thresholds` butuh plugin
`venturo-kinerja` terpasang di Claude Code atau `KINERJA_PLUGIN_DIR=<venturo-claude>/plugins/venturo-kinerja`.
Setup pertama kali (FVM, env, flavor, signing): README.

Baca saat dibutuhkan: fitur/layar baru → `docs/ADD_FEATURE.md`; butuh widget → cek `docs/COMPONENTS.md`
dulu; flavor, Firebase, Shorebird, keamanan → `docs/FLAVORS.md`, `docs/FIREBASE.md`,
`docs/SHOREBIRD.md`, `docs/SECURITY.md`.

## Konvensi yang berbeda dari kebiasaan

- Import selalu `package:venturo_skeleton/...`, tidak relatif (`always_use_package_imports`).
- Tanpa nilai literal di logika dan UI: warna `AppColors`, jarak/radius `AppSizes`, gaya teks
  `context.textTheme`, teks `AppStrings`, endpoint `ApiConstants`, key storage `StorageKeys`,
  base URL/flag `AppConfig`, nama route `Routes`.
- Log lewat `AppLogger` (no-op di release); `avoid_print` bernilai error.
- Event analytics lewat `AnalyticsService`, error non-fatal lewat `CrashReportingService`; keduanya
  no-op bila flavor mematikan Firebase. Firebase Analytics/Crashlytics tidak dipanggil langsung.
- `flutter run` tanpa `-t` = flavor dev; konfigurasi runtime datang dari `--dart-define-from-file`.

## Gotcha

- `lib/firebase_options.dart` gitignored tetapi di-import `lib/bootstrap.dart`: clone baru gagal
  `flutter analyze` sampai `make analyze` menulis placeholder atau `flutterfire configure` dijalankan.
- `Platform.isIOS` / `dart:io` di UI mengabaikan `AppPlatform.override` yang dipakai gallery
  untuk preview Cupertino/Material; keputusan tampilan hanya lewat `AppPlatform.isCupertino`.
- Kode lama masih punya info analyzer (mis. `unawaited_futures`) dan file yang belum di-`dart format`:
  `make analyze` dan `make format-check` hanya menilai file yang berubah, jadi menyentuh file lama
  berarti ikut merapikan seluruh file itu.
- `thresholds.py` untuk Dart memakai analyzer heuristik: parameter bernama `{a, b}` dihitung per item
  (`runGuarded` sudah 5), dan file yang `extends StatelessWidget`/`StatefulWidget`/`State<` dinilai
  komponen UI (300 baris). File yang sudah di atas batas gagal begitu satu barisnya berubah.
- `make thresholds` melapor fungsi yang barisnya disentuh diff; mengubah satu baris di fungsi panjang
  lama tetap menghasilkan temuan.

## Larangan keras

- Tidak melompati lapisan: View → Controller → Repository → Provider. Controller tidak meng-import
  `Dio`/provider; view tidak memanggil repository.
- Tidak ada API key, secret, atau token di kode Dart maupun file yang di-commit: lewat
  `env/<flavor>.json` (gitignored) + `--dart-define-from-file`, dibaca `AppConfig`/`String.fromEnvironment`.
- Token dan rahasia hanya di `SecureStorageService` (Keychain/Keystore), tidak pernah `get_storage`
  atau SharedPreferences.
- Token, password, dan data pribadi tidak masuk log.
- Tidak commit `env/*.json`, `google-services.json`, `GoogleService-Info.plist`,
  `lib/firebase_options.dart`, `key.properties`, atau keystore.
- `// ignore:` wajib menyebut lint dan alasannya (`// ignore: avoid_dynamic_calls — payload SDK pihak ketiga`).
- Tidak push ke branch PR setelah PR di-approve (dihitung pelanggaran, tidak direview).

## Standar review Kinerja

PR dinilai otomatis di kinerja.venturo.id; `make check` dan hook menegakkan sebagian besar.

- Struktur (−10 per temuan): fungsi ≤50 baris dari signature sampai `}` termasuk baris kosong dan
  komentar — `build()` ikut batas ini (rule stack Flutter menyebut 80, tetapi ambang 50 yang
  menentukan); kompleksitas ≤10; nesting ≤4; parameter ≤5; file ≤800 baris; file widget ≤300 baris;
  tanpa duplikasi; tanpa magic value (konstanta di atas; literal di test dikecualikan); tanpa kode mati.
- State layar memakai `ViewStatus` lewat `BaseController`, bukan kumpulan boolean; loading, error,
  success, dan empty ditangani semuanya (`AppStateView`).
- `Future` di-`await` atau dibungkus `unawaited(...)`; `BuildContext` setelah `await` hanya dengan cek
  `context.mounted`; `TextEditingController`/`ScrollController`/`Timer` dibuang di `onClose`/`dispose`.
- Setiap fungsi yang diubah punya test: unit test untuk controller/repository (repository palsu),
  widget test untuk interaksi kritis (login, submit form). Contoh di `test/`.
- Doc sync (10 poin, biner): perubahan `ApiConstants`, provider, model `fromJson`/`toJson` membawa
  update `docs/api/` di PR yang sama (dicek `make check-doc-sync`). Setiap perubahan `lib/` atau
  `pubspec.yaml` = entri di `CHANGELOG.md` bagian `## [Unreleased]`.
- Commit: subject `type(scope)?!?: deskripsi` (type `build|chore|ci|docs|feat|fix|perf|refactor|revert|style|test`)
  dan kode issue Space `[KODE-123]` di setiap commit; tanpa itu PR tidak dinilai.
- Deskripsi PR ditulis sebelum push pertama (mengedit deskripsi tidak memicu review ulang) dan hanya
  berisi fakta yang ada di diff.

## Delegasi sub-agent

Batas umum: sub-agent tidak commit, push, atau membuat PR; hasilnya diperiksa agent utama.

1. **Eksplorasi sebelum mengubah kode** — agent `Explore`
   - Pemicu: akan mengubah method controller/repository/provider, model, atau widget global yang dipakai di luar file itu.
   - Input: path file + nama simbol yang akan diubah; scope `lib/`, `test/`, `docs/api/`.
   - Output: daftar `path:line` pemakai, test yang menutupinya, dan dokumen kontrak terkait — satu baris per item, maks 30 baris.
   - Batas: read-only; maks 4 paralel (satu per file atau modul).
2. **Rencana perubahan besar** — agent `Plan`
   - Pemicu: perubahan menyentuh lebih dari 3 file, lebih dari satu modul, atau alur auth/sesi/interceptor.
   - Input: tujuan issue Space, hasil eksplorasi, file `.claude/rules/` yang berlaku.
   - Output: langkah bernomor; tiap langkah menyebut file, test yang ditambah, dan dokumen yang diupdate.
   - Batas: read-only; 1 agent.
3. **Verifikasi calon temuan** — agent `general-purpose`
   - Pemicu: ada temuan dari review, analyzer, thresholds, atau agent lain yang belum terbukti.
   - Input: satu temuan (kategori, `path:line`, klaim); scope file itu dan pemakainya.
   - Output: `CONFIRMED` / `REJECTED` + bukti `path:line` + alasan maks 2 kalimat.
   - Batas: read-only (boleh menjalankan `flutter test` dan `make thresholds`); maks 3 paralel.
4. **Review diff sebelum PR** — agent `general-purpose`
   - Pemicu: sebelum push pertama atau sebelum membuka PR.
   - Input: output `git diff <BASE>...HEAD`, bagian "Standar review Kinerja" di atas, dan rules yang berlaku untuk file di diff.
   - Output: daftar `[severity] kategori path:line — ringkasan` maks 15 butir, atau `bersih`.
   - Batas: read-only; 1 agent.
5. **Sinkron dokumen setelah kontrak API berubah** — agent `general-purpose`
   - Pemicu: `make check-doc-sync` atau `make check-changelog` gagal.
   - Input: diff `ApiConstants`/provider/model/repository; scope hanya `docs/api/` dan `CHANGELOG.md`.
   - Output: daftar file dokumen yang diubah + satu kalimat per file.
   - Batas: boleh edit hanya file di scope itu; 1 agent.
