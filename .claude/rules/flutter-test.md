---
paths:
  - "test/**"
---

# Test

- Struktur folder test mengikuti `lib/` (`test/app/core/...`,
  `test/modules/<fitur>/...`); nama file `<file_yang_diuji>_test.dart`.
- Repository palsu: `class FakeXRepository extends Fake implements XRepository`
  (`Fake` dari `flutter_test`) dan override hanya method yang dipakai; catat
  argumen panggilan di field supaya bisa di-assert.
- GetX: `Get.testMode = true` di `setUp`, `Get.reset()` di `tearDown`; daftarkan
  fake dengan `Get.put<XRepository>(fake)` sebelum controller dibuat.
- Widget test membungkus layar dengan `GetMaterialApp` + `getPages` minimal; bila
  ada `AppSnackbar`, pompa melewati durasinya supaya tidak ada timer tertinggal.
- Fungsi di file test juga dinilai batas 50 baris: `main()` hanya memanggil
  `group(...)` per bagian, isi tiap bagian di fungsi terpisah.
- Test menguji perilaku yang bisa salah (cabang sukses, gagal, kosong, validasi),
  bukan `expect(true, isTrue)`.
