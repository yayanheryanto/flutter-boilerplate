# Lelang — Daftar Lelang

## Alur

```
Dashboard ── tap Mobil ──▶ /auction-list?product_id=MM4 ──GET /auctions?product_id=MM4──▶ daftar lelang mobil
          ── tap Motor ──▶ /auction-list?product_id=MM2 ──GET /auctions?product_id=MM2──▶ daftar lelang motor
tap kartu ──▶ /auction-detail/{auction_id} ──GET /auctions/{auction_id}──▶ detail lelang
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

## `GET /auctions/{auction_id}`

Halaman "Live Auction": foto, nama & tahun, Harga Dasar (+ catatan PPN),
Grade, kartu **Info Lelang**, **Estimasi Biaya Admin**, **Detail Barang**,
tombol **Beli NPL**. Loading → skeleton; gagal → pesan + "Coba lagi".

```json
{
  "reff_no": "23112121044510651700575485295",
  "response": {
    "auction_id": "AUC-MM4-001",
    "product_id": "MM4",
    "name": "DAIHATSU GRAND MAX BV - 1.3",
    "year": "2021",
    "base_price": 106000000,
    "ppn_percent": 10,
    "image_url": "https://…",
    "grades": [
      { "name": "Interior", "grade": "A" },
      { "name": "Eksterior", "grade": "D" },
      { "name": "Rangka", "grade": "B" },
      { "name": "Mesin", "grade": "C" }
    ],
    "auction_date": "2026-12-12T10:00:00+07:00",
    "location": "Fatmawati",
    "unit_block": "A",
    "pic": { "name": "Dinda", "phone": "0817637826372" },
    "admin_fee": 2500000,
    "specs": [
      { "label": "Tahun", "value": "2021" },
      { "label": "Transmisi", "value": "MT" },
      { "label": "Kapasitas Mesin", "value": "1.5" },
      { "label": "Kilometer", "value": "80.000 km" },
      { "label": "Nomor Polisi", "value": "B4811BBC" },
      { "label": "STNK", "value": "2026-12-01" },
      { "label": "BPKB", "value": "14 Hari Kerja" }
    ]
  }
}
```

| Field | Tipe | Keterangan |
|---|---|---|
| `year` | string | "Tahun 2021" di bawah nama |
| `base_price` | number | Harga Dasar |
| `ppn_percent` | number | Catatan "*Terdapat biaya PPN 10%" (harga dasar & biaya admin); 0 → tanpa catatan |
| `grades` | array | `{ name, grade }`, ditampilkan berurutan |
| `auction_date` | string | ISO 8601; tampil "12 Desember 2026, 10.00 WIB" |
| `location`, `unit_block` | string | Lokasi Lelang, Blok Unit |
| `pic` | object | Nomor PIC: "Dinda 0817637826372" |
| `admin_fee` | number | Estimasi Biaya Admin |
| `specs` | array | `{ label, value }` Detail Barang, urutan dari backend |

`404` bila lelang tidak ditemukan.

## Data mock

- `MM4` → 6 lelang mobil, `MM2` → 6 lelang motor (`auction_mock_api.dart`).
- Tanpa `product_id` → semua; `product_id` lain → `[]`.
- Detail tersedia untuk ke-12 lelang; id lain → 404.
