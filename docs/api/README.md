# Konvensi API

## Pagination

Semua endpoint daftar memakai pola yang sama (offset):

| Query | Keterangan |
|---|---|
| `page` | Halaman, mulai `1` (default `1`) |
| `per_page` | Item per halaman (default `10`, maks. `50`) |

Response:

```json
{
  "reff_no": "…",
  "response": {
    "items": [ … ],
    "pagination": { "page": 1, "per_page": 10, "total": 25, "has_more": true }
  }
}
```

- Daftar ringkas di dashboard memakai halaman pertama dengan `per_page` kecil
  (mis. `?page=1&per_page=5`), tanpa parameter khusus.
- Aplikasi berhenti memuat halaman berikutnya bila `has_more` = `false`.
- Model bersama: `lib/core/network/models/pagination_model.dart`.

| Endpoint | Pemakaian |
|---|---|
| `GET /articles` | Dashboard `per_page=5`; halaman semua artikel `per_page=10` + infinite scroll ([article.md](article.md)) |
| `GET /notifications` | `per_page=10` + infinite scroll; badge lonceng `per_page=1` (hanya `unread_count`) ([notification.md](notification.md)) |
| `GET /npl/orders?status=pending`, `GET /npl/numbers?status=active` | Tab NPL (Tagihan / NPL Aktif) `per_page=10` + infinite scroll ([npl.md](npl.md)) |
| `GET /auctions` | Jadwal Lelang `per_page=5`; daftar lelang `per_page=10` + infinite scroll; Ikut Lelang `per_page=5` per status + Lihat Semua ([auction.md](auction.md)) |
