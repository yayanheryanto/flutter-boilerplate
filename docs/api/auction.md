# Lelang

Satu lelang = satu unit. Daftar dari dashboard dan tab **Ikut Lelang** memakai
endpoint yang sama, `GET /auctions`.

## Alur

```
Dashboard ── tap Mobil ──▶ /auction-list?product_id=MM4 ──GET /auctions?product_id=MM4──▶ daftar lelang mobil
          ── tap Motor ──▶ /auction-list?product_id=MM2 ──GET /auctions?product_id=MM2──▶ daftar lelang motor
          ── Jadwal Lelang ──GET /auctions?product_id=all&page=1&per_page=5──▶ 5 kartu terdekat
                         ── Lihat Semua ──▶ /auction-list?product_id=all ──GET /auctions?product_id=all──▶ semua kategori
Ikut Lelang ── pilih Mobil/Motor ──GET /auctions?product_id=…──▶ dibagi Sedang Berlangsung (live) / Akan Datang (upcoming)
            ── Elektronik ──▶ halaman "Fitur ini belum tersedia"
tap kartu (daftar / Ikut Lelang) ──▶ /auction-detail/{auction_id} ──GET /auctions/{auction_id}──▶ detail lelang
tombol Ikut Lelang (kartu live / detail live) ──▶ /live-auction
```

| Kategori | `product_id` |
|---|---|
| Mobil | `MM4` |
| Motor | `MM2` |

Elektronik belum tersedia (halaman "Fitur ini belum tersedia").

Pencarian, urutan, dan filter harga masih dilakukan di aplikasi terhadap data
yang sudah dimuat:

| Urutan | Dasar |
|---|---|
| (belum dipilih, default) | urutan asli dari response |
| Terbaru | `created_at` terbaru → terlama |
| Harga Terendah / Tertinggi | `price` |

Response sudah memakai pagination standar (`page`, `per_page`, `pagination`),
tapi aplikasi masih memuat satu halaman `per_page=50` karena urutan & filter
masih di aplikasi. Untuk infinite scroll, urutan & filter perlu dipindah ke
backend dulu (mis. `?sort=newest&min_price=&max_price=&q=`).

## `GET /auctions`

| Query | Wajib | Keterangan |
|---|---|---|
| `product_id` | Tidak | `MM4` mobil, `MM2` motor; `all` / kosong = semua |
| `status` | Tidak | `live` / `upcoming`; kosong = keduanya |
| `page` | Tidak | Halaman, mulai `1` (default `1`) |
| `per_page` | Tidak | Item per halaman (default `10`, maks. `50`). Jadwal Lelang `5`; daftar lelang & Ikut Lelang `50` |

Urutan default response: `start_at` terdekat dulu (yang berlangsung di atas).

`product_id` di query karena menyaring koleksi lelang (sama seperti nanti
`search`, `sort`, `page`).

Hanya mengirim lelang yang **akan datang** atau **sedang berlangsung** (sama
seperti Ikut Lelang); lelang yang sudah selesai tidak dikirim. Ikut Lelang
memanggil sekali tanpa `status` lalu membaginya di aplikasi (urut `start_at`).
Response kosong → aplikasi menampilkan ilustrasi
"Belum ada lelang saat ini" (berbeda dengan hasil pencarian/filter kosong).

Response 200:

```json
{
  "reff_no": "23112121044510651700575485295",
  "response": {
    "items": [
      {
        "auction_id": "AUC-MM4-001",
        "product_id": "MM4",
        "name": "DAIHATSU GRAND MAX BV - 1.3",
        "price": 125000000,
        "location": "Fatmawati",
        "branch": { "code": "JKS", "name": "Jakarta Selatan" },
        "start_at": "2026-12-12T10:00:00+07:00",
        "end_at": "2026-12-12T13:00:00+07:00",
        "status": "upcoming",
        "image_url": "https://…",
        "created_at": "2026-11-28T09:15:00+07:00"
      }
    ],
    "pagination": { "page": 1, "per_page": 50, "total": 11, "has_more": false }
  }
}
```

| Field | Tipe | Keterangan |
|---|---|---|
| `auction_id` | string | ID lelang |
| `product_id` | string | Jenis produk |
| `name` | string | Nama unit |
| `price` | number | Harga dasar (Rupiah) |
| `location` | string | Lokasi lelang |
| `branch` | object | Cabang MF; kartu Ikut Lelang: "Mega Finance Jakarta Selatan" |
| `start_at` / `end_at` | string | ISO 8601; daftar: "12 Des 2026, 10.00", Ikut Lelang: "12 Des 2026  \|  10.00 - 13.00" |
| `status` | string | `live` / `upcoming` (jam server); menentukan section Ikut Lelang & tombol |
| `image_url` | string \| null | Foto unit; `null` → kotak abu-abu (daftar) / ikon kategori (Ikut Lelang) |
| `created_at` | string | Waktu lelang ditayangkan (ISO 8601); urutan **Terbaru** = `created_at` terbaru di atas |

## `GET /auctions/{auction_id}`

Halaman detail lelang, dari atas:
- Foto unit (geser / panah kiri-kanan), baris **Kondisi 85%** dan penanda foto **3/12**
- Nama, "Tahun 2021", **Harga Dasar** (+ catatan PPN), **Grade**
- **Info Lelang**: Jadwal Lelang (mulai–selesai), Lokasi Lelang, Cabang MF, Blok Unit, Nomor PIC
- **Estimasi Biaya Admin** (+ catatan PPN)
- **Detail Barang** (`specs`) + sub-bagian **Dokumen** (`documents`, Ada / Tidak Ada)
- **Deskripsi Barang**, **Keterangan Tambahan** (poin-poin)
- Tombol **Ikut Lelang** → halaman Live Auction (`/live-auction`); aktif hanya bila `status` = `live`
  (`upcoming` → nonaktif "Belum Dimulai", `ended` → nonaktif "Lelang Selesai")

Loading → skeleton; gagal → pesan + "Coba lagi". Bagian yang datanya kosong
tidak ditampilkan.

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
    "condition_percent": 80,
    "image_urls": ["https://…/1.jpg", "https://…/2.jpg"],
    "grades": [
      { "name": "Interior", "grade": "A" },
      { "name": "Eksterior", "grade": "D" },
      { "name": "Rangka", "grade": "B" },
      { "name": "Mesin", "grade": "C" }
    ],
    "start_at": "2026-12-12T10:00:00+07:00",
    "end_at": "2026-12-12T13:00:00+07:00",
    "status": "upcoming",
    "location": "Fatmawati",
    "branch": { "code": "JKS", "name": "Jakarta Selatan" },
    "unit_block": "A",
    "pic": { "name": "Dinda", "phone": "0817637826372" },
    "admin_fee": 2500000,
    "specs": [
      { "label": "Merk", "value": "Daihatsu" },
      { "label": "Series", "value": "Grand Max" },
      { "label": "Tipe", "value": "BV 1.3" },
      { "label": "Tahun Kendaraan", "value": "2021" },
      { "label": "Transmisi", "value": "MT" },
      { "label": "Kapasitas Mesin", "value": "1.3" },
      { "label": "No Polisi", "value": "B 4811 BBC" },
      { "label": "No Rangka", "value": "MHKV1AA2JMK012345" },
      { "label": "No Mesin", "value": "3SZ-B123456" },
      { "label": "Warna", "value": "Silver" },
      { "label": "Kilometer", "value": "80.000" },
      { "label": "Bahan Bakar", "value": "Bensin" },
      { "label": "Kondisi", "value": "80%" },
      { "label": "Tanggal STNK", "value": "01-12-2026" }
    ],
    "documents": [
      { "name": "BPKB Fisik", "available": true },
      { "name": "STNK Fisik", "available": true },
      { "name": "Faktur", "available": true },
      { "name": "Kuitansi", "available": true },
      { "name": "KTP Pemilik", "available": false }
    ],
    "description": "Unit operasional, mesin halus. Cat bagian pintu belakang kusam.",
    "notes": [
      "Terdapat pengenaan biaya admin sebesar 1% dari harga yang disepakati.",
      "Terdapat biaya kirim jika barang ingin dikirim."
    ]
  }
}
```

| Field | Tipe | Keterangan |
|---|---|---|
| `year` | string | "Tahun 2021" di bawah nama |
| `base_price` | number | Harga Dasar |
| `ppn_percent` | number | Catatan "*Terdapat biaya PPN 10%" (harga dasar & biaya admin); 0 → tanpa catatan |
| `condition_percent` | number \| null | "Kondisi 80%" di bawah foto |
| `image_urls` | string[] | Foto unit (urutan tampil); penanda "1/12" |
| `grades` | array | `{ name, grade }`, ditampilkan berurutan |
| `start_at`, `end_at` | string | ISO 8601; tampil "12 Desember 2026, 10.00 - 13.00 WIB" |
| `status` | string | `live` / `upcoming` / `ended` (jam server); tombol Ikut Lelang aktif hanya saat `live` |
| `location` | string | Lokasi Lelang |
| `branch` | object | Cabang MF: "JKS - Jakarta Selatan" |
| `unit_block` | string | Blok Unit |
| `pic` | object | Nomor PIC: "Dinda 0817637826372" |
| `admin_fee` | number | Estimasi Biaya Admin |
| `specs` | array | `{ label, value }` Detail Barang, urutan dari backend |
| `documents` | array | `{ name, available }` → "Ada" / "Tidak Ada" |
| `description` | string | Deskripsi Barang |
| `notes` | string[] | Keterangan Tambahan, satu poin per item |

`404` bila lelang tidak ditemukan.

## Data mock

- `MM4` → 6 lelang mobil (2 berlangsung, 4 akan datang), `MM2` → 5 motor
  (1 berlangsung, 4 akan datang); AUC-MM2-006 sudah selesai sehingga tidak
  dikirim di daftar (detailnya tampil "Lelang Selesai").
- Jadwal sebagian lelang relatif terhadap waktu sekarang (berlangsung = mulai
  1 jam lalu, durasi 3 jam), jadi status selalu sesuai.
- `product_id=all` / tanpa `product_id` → semua (urut `start_at`); `page`/`per_page` memotong hasil;
  `product_id` lain → `[]`.
- Detail tersedia untuk ke-12 lelang; id lain → 404.
