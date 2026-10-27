---
paths:
  - "lib/bootstrap.dart"
  - "lib/main.dart"
  - "lib/main_*.dart"
  - "lib/app/core/config/**"
  - "lib/app/bindings/**"
  - "env/**"
---

# Bootstrap, flavor, dan konfigurasi

- Entry point `lib/main_<flavor>.dart` hanya memanggil `bootstrap(Flavor.x)`;
  `lib/main.dart` = flavor dev.
- Service app-wide (storage, secure storage, connectivity, permission, haptic,
  analytics, crash reporting, update) didaftarkan di `lib/bootstrap.dart`
  sebelum `runApp` dengan `Get.put(..., permanent: true)`. `DioClient` dan
  provider/repository lintas modul di `InitialBinding`.
- Flag per flavor (nama app, Firebase on/off, cert pin) di `FlavorConfig`;
  konfigurasi runtime (`baseUrl`, `useMock`, timeout) di `AppConfig`, dibaca dari
  `env/<flavor>.json` lewat `--dart-define-from-file` dan
  `String.fromEnvironment`/`bool.fromEnvironment`.
- Key baru di env: tambahkan ke ketiga `env/*.json.example` dengan nilai contoh
  (bukan nilai asli); `env/*.json` asli gitignored.
- Firebase boleh gagal init (opsi placeholder): bootstrap menangkapnya dan
  service analytics/crash reporting tetap no-op. Jangan membuat init Firebase
  menjadi syarat start. Detail: `docs/FLAVORS.md`, `docs/FIREBASE.md`.
