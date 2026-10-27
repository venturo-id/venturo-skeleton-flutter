# Products

**Version:** 1
**Base URL:** `AppConfig.baseUrl` (default `https://dummyjson.com`; override `BASE_URL` di `env/<flavor>.json`)
**Module:** `lib/app/modules/products/repositories/product_repository.dart`
**Last Updated:** 2026-10-27

## Overview

Daftar, pencarian, filter kategori, dan detail produk. Semua endpoint publik
(tanpa header `Authorization` wajib). Daftar memakai pagination `limit`/`skip`
dan dibaca oleh `PaginatedList.fromJson` dengan `itemsKey: 'products'`.

## Endpoints

| Method | Path | Konstanta | Query |
|---|---|---|---|
| GET | `/products` | `ApiConstants.products` | `limit`, `skip` |
| GET | `/products/search` | `ApiConstants.productsSearch` | `q`, `limit`, `skip` |
| GET | `/products/category/{slug}` | `ApiConstants.productsByCategory(slug)` | `limit`, `skip` |
| GET | `/products/category-list` | `ApiConstants.categoryList` | — |
| GET | `/products/{id}` | `ApiConstants.productById(id)` | — |

`limit` default 20, `skip` default 0.

### Response daftar (`/products`, `/products/search`, `/products/category/{slug}`)

```json
{ "products": [ { "id": 1, "title": "..." } ], "total": 194, "skip": 0, "limit": 20 }
```

`total`, `skip`, `limit` opsional; tanpa itu dianggap jumlah item di halaman ini.

### Objek produk (`ProductModel.fromJson`)

| Field | Tipe | Wajib |
|---|---|---|
| `id`, `stock` | number (integer) | tidak (default 0) |
| `title`, `description`, `category`, `thumbnail` | string | tidak (default `''`) |
| `price`, `discountPercentage`, `rating` | number | tidak (default 0) |
| `brand` | string | tidak (null) |
| `images` | string[] | tidak (default `[]`) |

### GET /products/category-list

Response 200: array string slug kategori, mis. `["beauty", "fragrances"]`.

### GET /products/{id}

Response 200: satu objek produk.

**Last Updated:** 2026-10-27 (dokumen awal dari `ProductRepository` dan `ProductModel`)
