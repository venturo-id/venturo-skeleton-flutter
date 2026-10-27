# Auth

**Version:** 1
**Base URL:** `AppConfig.baseUrl` (default `https://dummyjson.com`; override `BASE_URL` di `env/<flavor>.json`)
**Module:** `lib/app/shared/providers/auth_provider.dart`, `lib/app/shared/repositories/auth_repository.dart`
**Last Updated:** 2026-10-27

## Overview

Login, profil user yang sedang login, dan refresh token. Request yang butuh
login membawa header `Authorization: Bearer <accessToken>` (dipasang
`AuthInterceptor`). Response 401 memicu satu kali `POST /auth/refresh` lalu
request diulang (`UnauthorizedInterceptor`); bila refresh gagal, sesi dihapus.

Token disimpan di `SecureStorageService`; profil user di `StorageService`.
Error dari server dibaca dari field `message` (`ApiException`).

## Endpoints

| Method | Path | Konstanta | Auth |
|---|---|---|---|
| POST | `/auth/login` | `ApiConstants.login` | — |
| GET | `/auth/me` | `ApiConstants.me` | Bearer |
| POST | `/auth/refresh` | `ApiConstants.refresh` | — |

### POST /auth/login

Request body:

```json
{ "username": "emilys", "password": "emilyspass" }
```

Response 200 — field yang dibaca:

| Field | Tipe | Dipakai untuk |
|---|---|---|
| `id` | number | `UserModel.id` |
| `username`, `email`, `firstName`, `lastName` | string | `UserModel` |
| `image` | string, opsional | `UserModel.image` |
| `accessToken` (atau `token` di versi lama) | string | disimpan sebagai access token |
| `refreshToken` | string, opsional | disimpan sebagai refresh token |

### GET /auth/me

Response 200: objek user dengan field `UserModel` di atas.

### POST /auth/refresh

Request body:

```json
{ "refreshToken": "<refresh token>" }
```

Response 200: `accessToken` (atau `token`) dan `refreshToken`. Tanpa access
token di response, sesi dianggap berakhir.

**Last Updated:** 2026-10-27 (dokumen awal dari `AuthProvider` dan `UserModel`)
