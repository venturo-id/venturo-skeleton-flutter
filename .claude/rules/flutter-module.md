---
paths:
  - "lib/app/modules/**"
  - "lib/app/routes/**"
---

# Modul fitur

- Satu fitur = satu folder `lib/app/modules/<fitur>/` berisi `controllers/`,
  `views/`, `bindings/`, dan `views/widgets/` (widget yang hanya dipakai satu
  layar). Fitur bertingkat boleh satu level lagi, mis. `modules/auth/login/`.
- Setiap layar punya binding sendiri dan terdaftar di
  `lib/app/routes/app_pages.dart` (`GetPage(name:, page:, binding:)`); nama route
  hanya lewat konstanta `Routes.<nama>` di `app_routes.dart`, bukan string `'/x'`.
- DI di binding fitur: controller `Get.lazyPut(() => XController())`.
  Controller yang view-nya tidak membaca `controller` di `build` (mis. splash
  yang hanya navigasi di `onReady`) memakai `Get.put` — `lazyPut` tidak pernah
  terbuat tanpa `Get.find`.
- Repository yang hanya dipakai satu modul boleh tinggal di
  `modules/<fitur>/repositories/` dan didaftarkan di binding fitur itu
  (`lazyPut(..., fenix: true)`); yang dipakai lintas modul di `lib/app/shared/`
  dan `InitialBinding`.
- Widget yang dipakai 2+ layar pindah ke `lib/app/global_widgets/`.
- Langkah lengkap fitur baru: `docs/ADD_FEATURE.md`.
