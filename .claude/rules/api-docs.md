---
paths:
  - "docs/api/**"
  - "lib/app/core/constants/api_constants.dart"
  - "**/models/**"
---

# Kontrak API sisi klien (`docs/api/`)

- Satu file per domain: `docs/api/<domain>.md`, terdaftar di tabel "Documents"
  `docs/api/README.md` (jumlah endpoint ikut diupdate).
- Kepala file: `**Version:**`, `**Base URL:**`, `**Module:**` (file Dart yang
  memanggil endpoint), `**Last Updated:** YYYY-MM-DD`.
- Penanda last-updated ada dua dan keduanya diupdate di setiap perubahan isi:
  baris kepala `**Last Updated:** YYYY-MM-DD` dan baris penutup di akhir file
  `**Last Updated:** YYYY-MM-DD (<ringkasan perubahan>)`.
  `make check-doc-sync` menolak file kontrak yang berubah tanpa baris
  `**Last Updated:**` baru.
- Per endpoint: method, path, konstanta `ApiConstants`, syarat auth, field
  request yang dikirim, dan field response yang dibaca `fromJson` (tipe dan
  default bila kosong).
- Perubahan yang memutus kompatibilitas dengan versi app yang sudah rilis
  ditulis sebagai bagian `## ⚠️ Breaking Change (YYYY-MM-DD) — <judul>` di atas
  `## Overview`, terbaru di atas.
- Data contoh fiktif (bukan email/nama orang sungguhan, bukan token asli).
