# Lelang

Satu lelang = satu unit. Daftar dari dashboard dan tab **Ikut Lelang** memakai
endpoint yang sama, `GET /auctions`.

## Alur

```
Dashboard ── tap Mobil ──▶ /auction-list?product_id=MM4 ──GET /auctions?product_id=MM4──▶ daftar lelang mobil
          ── tap Motor ──▶ /auction-list?product_id=MM2 ──GET /auctions?product_id=MM2──▶ daftar lelang motor
          ── Jadwal Lelang ──GET /auctions?product_id=all&page=1&per_page=5──▶ 5 kartu terdekat
                         ── Lihat Semua ──▶ /auction-list?product_id=all ──GET /auctions?product_id=all──▶ semua kategori
Ikut Lelang ── pilih Mobil/Motor ──GET /auctions?product_id=…&status=live&per_page=5──▶ Sedang Berlangsung
                                 ──GET /auctions?product_id=…&status=upcoming&per_page=5──▶ Akan Datang
            ── Lihat Semua (bila has_more) ──▶ /auction-list?product_id=…&status=live|upcoming
            ── Elektronik ──▶ halaman "Fitur ini belum tersedia"
tap kartu (daftar / Ikut Lelang) ──▶ /auction-detail/{auction_id} ──GET /auctions/{auction_id}──▶ detail lelang
tombol Ikut Lelang (kartu live / detail live) ──▶ /live-auction
```

| Kategori | `product_id` |
|---|---|
| Mobil | `MM4` |
| Motor | `MM2` |

Elektronik belum tersedia (halaman "Fitur ini belum tersedia").

Daftar lelang (`/auction-list`): 10 per halaman dengan infinite scroll.
Pencarian, urutan, dan filter harga dikirim ke server; setiap perubahan memuat
ulang dari halaman 1 (skeleton). Pencarian dikirim 400 ms setelah berhenti
mengetik. Pull-to-refresh memuat ulang halaman 1 dengan pencarian/urutan/filter
yang aktif (data lama tetap tampil selama memuat). Halaman berikutnya: 2 kartu
skeleton di bawah grid; gagal → "Coba lagi".

| Urutan | `sort` | Dasar |
|---|---|---|
| (belum dipilih, default) | – | `start_at` terdekat |
| Terbaru | `newest` | `created_at` terbaru → terlama |
| Harga Terendah | `lowest_price` | `price` naik |
| Harga Tertinggi | `highest_price` | `price` turun |

Kosong tanpa pencarian/filter → ilustrasi "Belum ada lelang saat ini"; kosong
dengan pencarian/filter → "Tidak ada lelang yang cocok…".

## `GET /auctions`

| Query | Wajib | Keterangan |
|---|---|---|
| `product_id` | Tidak | `MM4` mobil, `MM2` motor; `all` / kosong = semua |
| `status` | Tidak | `live` / `upcoming`; kosong = keduanya |
| `page` | Tidak | Halaman, mulai `1` (default `1`) |
| `per_page` | Tidak | Item per halaman (default `10`, maks. `50`). Jadwal Lelang `5`; daftar lelang `10`; Ikut Lelang `5` per section |
| `q` | Tidak | Cari di nama unit / lokasi |
| `sort` | Tidak | `newest` / `lowest_price` / `highest_price`; kosong = `start_at` terdekat |
| `min_price` / `max_price` | Tidak | Rentang harga (Rupiah) |

Urutan default response: `start_at` terdekat dulu (yang berlangsung di atas).

`product_id` di query karena menyaring koleksi lelang (sama seperti nanti
`search`, `sort`, `page`).

Hanya mengirim lelang yang **akan datang** atau **sedang berlangsung** (sama
seperti Ikut Lelang); lelang yang sudah selesai tidak dikirim. Ikut Lelang
memanggil dua kali paralel (`status=live` & `status=upcoming`, `per_page=5`);
"Lihat Semua" muncul di section yang `has_more` dan membuka daftar lelang
dengan filter `status` tersebut (10 per halaman + infinite scroll).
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
- Tombol **Ikut Lelang** → dialog NPL → halaman Live Auction (`/live-auction`); aktif hanya bila `status` = `live`
  (`upcoming` → nonaktif "Belum Dimulai", `ended` → nonaktif "Lelang Selesai")
- Sudah ikut (`my_participation` terisi) dan `status` = `live` → tombol **Lanjutkan Lelang**,
  langsung ke Live Auction tanpa dialog NPL. Kembali dari Live Auction / dialog → detail
  dimuat ulang tanpa skeleton.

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
    ],
    "my_participation": { "npl_number": "12345678", "joined_at": "2026-12-10T10:05:00+07:00" }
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
| `my_participation` | object \| null | Keikutsertaan pengguna (dari token): `npl_number`, `joined_at`. Terisi setelah NPL lolos `POST …/npl/verify` untuk lelang ini; `null` = belum ikut → tombol "Ikut Lelang", terisi + `live` → "Lanjutkan Lelang" |

`404` bila lelang tidak ditemukan.

## `POST /auctions/{auction_id}/npl/verify`

Dipanggil saat menekan **Ikut Lelang** (detail lelang, kartu Ikut Lelang,
Jadwal Lelang dashboard): aplikasi menampilkan dialog **Masukkan Nomor NPL**
(8 digit angka), memverifikasi ke server, lalu membuka live auction bila valid.

```
tap "Ikut Lelang" ──▶ dialog NPL ──POST /auctions/{auction_id}/npl/verify──▶ valid → /live-auction/{auction_id}
                                                                         └─ tidak valid → pesan di bawah kolom NPL
```

Body:
```json
{ "npl_number": "12345678" }
```

Response 200:
```json
{
  "reff_no": "…",
  "response": { "auction_id": "AUC-MM4-001", "npl_number": "12345678", "deposit": 5000000 }
}
```

Error 422 (pesan `errors.npl_number` tampil di bawah kolom):

| `code` | Pesan |
|---|---|
| `NPL_INVALID_FORMAT` | Nomor NPL harus 8 digit angka |
| `NPL_NOT_FOUND` | Nomor NPL tidak ditemukan |
| `NPL_NOT_FOR_AUCTION` | Nomor NPL tidak berlaku untuk lelang ini |
| `NPL_USED` | Nomor NPL sudah digunakan |
| `AUCTION_NOT_LIVE` | Lelang sedang tidak berlangsung (tanpa `errors`) |

```json
{ "message": "Nomor NPL tidak ditemukan", "code": "NPL_NOT_FOUND", "errors": { "npl_number": ["Nomor NPL tidak ditemukan"] } }
```

Perilaku dialog:
- Hanya angka, maks. 8 digit; tombol **Masuk Lelang** aktif setelah 8 digit.
- Loading di tombol selama verifikasi; mengubah input menghapus pesan error.
- NPL yang lolos verifikasi diingat per lelang selama aplikasi berjalan dan
  diisi otomatis saat dialog dibuka lagi (tetap diverifikasi ulang).
- Server sebaiknya mencatat NPL terverifikasi per user + lelang agar socket
  live auction bisa menolak penawaran tanpa NPL (`bid_rejected` `not_eligible`).

## Data mock

- NPL (8 digit): `12345678` valid untuk lelang yang sedang berlangsung
  (deposit mobil Rp5.000.000, motor Rp1.000.000); `87654321` →
  `NPL_NOT_FOR_AUCTION`; `11112222` → `NPL_USED`; lainnya → `NPL_NOT_FOUND`.

- 25 lelang aktif (13 mobil, 12 motor): 12 lelang awal + 14 tambahan
  (`AUC-MM4-007…013`, `AUC-MM2-007…013`, jadwal 19–31 Des 2026).
  AUC-MM2-006 sudah selesai sehingga tidak dikirim di daftar (detailnya
  tampil "Lelang Selesai").
- `product_id=all` → 25 lelang = 3 halaman (`per_page=10`: 10, 10, 5).
- `AUC-MM4-002` berakhir 3 menit setelah aplikasi dibuka (untuk mencoba akhir lelang live); setelahnya tidak muncul di daftar.
- Jadwal sebagian lelang relatif terhadap waktu sekarang (berlangsung = mulai
  1 jam lalu, durasi 3 jam), jadi status selalu sesuai.
- `q`, `sort`, `min_price`, `max_price`, `status` didukung; `product_id` lain → `[]`.
- Detail tersedia untuk ke-26 lelang; id lain → 404.
- `my_participation`: lelang yang NPL-nya pernah lolos verifikasi selama app berjalan (satu pengguna mock).
