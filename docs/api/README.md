# Kontrak API sisi klien

Dokumen di folder ini mencatat kontrak API **seperti yang dipakai aplikasi**:
endpoint yang dipanggil, field request yang dikirim, dan field response yang
dibaca `fromJson`. Sumber kebenaran kontrak tetap dokumen backend; file di sini
menjadi bukti bahwa sisi klien ikut berubah ketika kontrak berubah.

Skeleton memakai [dummyjson.com](https://dummyjson.com) sebagai backend contoh.
Project turunan mengganti isi file di sini dengan kontrak backend-nya sendiri.

## Kapan file di sini wajib diupdate

`scripts/check-doc-sync.sh` (bagian dari `make check` dan CI) gagal bila PR
mengubah salah satu file berikut tanpa mengubah dokumen di `docs/api/`:

- `lib/app/core/constants/api_constants.dart` (path endpoint);
- file di `providers/` atau `models/` mana pun di `lib/`;
- file lain di `lib/` yang baris tambah/hapusnya memuat `ApiConstants.`,
  `fromJson`, atau `toJson` (mis. repository modul yang memanggil Dio langsung).

Refactor yang tidak mengubah kontrak: beri label PR `no-doc-change`
(lokal: `DOC_SYNC_SKIP=1 make check-doc-sync`).

## Format file

Aturan lengkap ada di `.claude/rules/api-docs.md`. Ringkasnya: satu file per
domain, kepala `**Version:**`, `**Base URL:**`, `**Module:**`,
`**Last Updated:** YYYY-MM-DD`, dan baris penutup
`**Last Updated:** YYYY-MM-DD (<ringkasan perubahan>)`.

## Documents

| Domain | File | Endpoint |
|---|---|---|
| Auth | [auth.md](auth.md) | 3 |
| Products | [products.md](products.md) | 5 |
