---
paths:
  - "lib/app/shared/**"
  - "**/repositories/**"
  - "**/providers/**"
  - "lib/app/core/network/**"
---

# Lapisan data (repository, provider, model, service)

- Controller hanya bicara ke repository. Provider memegang `Dio`, satu method per
  endpoint, parse JSON, dan **throw** — tidak menangkap error, tidak menyentuh
  storage, tidak bercabang mock.
- Repository `extends BaseRepository`, mengembalikan `ApiResult<T>`, dan tidak
  pernah throw: seluruh isi method dibungkus `guard(() async { ... })` sehingga
  `DioException`/`ApiException`/error lain menjadi `ApiFailure`. Cabang
  `_config.useMock` ada di dalam `guard`.
- Pesan error ke UI hanya dari `ApiException.message`; `DioException` mentah dan
  stack trace tidak pernah sampai ke controller.
- Retry dan refresh token sudah di interceptor (`RetryInterceptor`,
  `UnauthorizedInterceptor`); jangan menambah loop retry per pemanggilan.
- Model immutable (`final`, `const` constructor), `fromJson` defensif (cast
  null-safe + default), `toJson` bila disimpan; logika hanya getter terhitung.
- Token/rahasia hanya di `SecureStorageService`; `StorageService`
  (`get_storage`) hanya untuk data non-rahasia (profil, preferensi).
- Mengubah endpoint, field request, atau `fromJson`/`toJson` = mengubah kontrak:
  update `docs/api/` di PR yang sama (`.claude/rules/api-docs.md`).
