---
paths:
  - "**/controllers/**"
  - "lib/app/core/base/**"
---

# Controller

- Setiap controller `extends BaseController`. Muat data utama layar dengan
  `runGuarded(...)` (mengatur `ViewStatus` loading → success/empty/error);
  submit/hapus/toggle dengan `runAction(...)` (mengatur `isBusy`, menahan tap
  ganda). Jangan menulis flag loading atau try/catch sendiri.
- State berupa `Rx`/`Rxn`/`RxList` + `ViewStatus`, bukan kumpulan boolean
  (`isLoading`, `isError`, `hasData`). Keempat status (loading, error,
  success, empty) ditangani view lewat `AppStateView`.
- Dilarang di controller: `BuildContext`, widget, `MediaQuery`, `Dio`/provider,
  URL backend, `Platform.isIOS`. Boleh: navigasi `Get.toNamed`/`Get.offAllNamed`
  dan `AppSnackbar` (umpan balik tanpa context).
- Dialog/sheet/picker yang mengumpulkan input dibuka dari view; hasilnya
  diteruskan ke method controller.
- `TextEditingController`, `ScrollController`, `FocusNode`, `Timer`,
  `StreamSubscription` dibuang di `onClose`.
- Dependency lewat `Get.find<T>()` di field; jangan membuat repository di
  dalam controller. Test controller mendaftarkan repository palsu dengan
  `Get.put<T>(fake)` sebelum controller dibuat (contoh: `test/modules/`).
