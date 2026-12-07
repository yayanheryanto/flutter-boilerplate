# Lelang — Daftar Lelang

## Alur

```
Dashboard ── tap Mobil ──▶ /auction-list?product_id=MM4 ──GET /auctions?product_id=MM4──▶ daftar lelang mobil
          ── tap Motor ──▶ /auction-list?product_id=MM2 ──GET /auctions?product_id=MM2──▶ daftar lelang motor
```

| Kategori | `product_id` |
|---|---|
| Mobil | `MM4` |
| Motor | `MM2` |

Elektronik belum tersedia (halaman "Fitur ini belum tersedia").

Pencarian, urutan (Terbaru / Harga Terendah / Harga Tertinggi), dan filter
harga masih dilakukan di aplikasi terhadap data yang sudah dimuat.

## `GET /auctions`

| Query | Wajib | Keterangan |
|---|---|---|
| `product_id` | Tidak | `MM4` mobil, `MM2` motor; kosong = semua |

`product_id` di query karena menyaring koleksi lelang (sama seperti nanti
`search`, `sort`, `page`).

Response 200:

```json
{
  "reff_no": "23112121044510651700575485295",
  "response": [
    {
      "auction_id": "AUC-MM4-001",
      "product_id": "MM4",
      "name": "DAIHATSU GRAND MAX BV - 1.3",
      "price": 125000000,
      "location": "Fatmawati",
      "auction_date": "2026-12-12T10:00:00+07:00",
      "image_url": "https://…"
    }
  ]
}
```

| Field | Tipe | Keterangan |
|---|---|---|
| `auction_id` | string | ID lelang |
| `product_id` | string | Jenis produk |
| `name` | string | Nama unit |
| `price` | number | Harga dasar (Rupiah) |
| `location` | string | Lokasi lelang |
| `auction_date` | string | Waktu lelang, ISO 8601 dengan zona waktu; tampil "12 Des 2026, 10.00" |
| `image_url` | string \| null | Foto unit; `null` → kotak abu-abu |

## Data mock

- `MM4` → 6 lelang mobil, `MM2` → 6 lelang motor (`auction_mock_api.dart`).
- Tanpa `product_id` → semua; `product_id` lain → `[]`.
