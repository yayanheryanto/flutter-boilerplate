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

Pencarian, urutan, dan filter harga masih dilakukan di aplikasi terhadap data
yang sudah dimuat:

| Urutan | Dasar |
|---|---|
| (belum dipilih, default) | urutan asli dari response |
| Terbaru | `created_at` terbaru → terlama |
| Harga Terendah / Tertinggi | `price` |

Bila nanti memakai pagination, urutan & filter perlu dipindah ke backend
(mis. `?sort=newest&min_price=&max_price=`).

## `GET /auctions`

| Query | Wajib | Keterangan |
|---|---|---|
| `product_id` | Tidak | `MM4` mobil, `MM2` motor; kosong = semua |

`product_id` di query karena menyaring koleksi lelang (sama seperti nanti
`search`, `sort`, `page`).

Hanya mengirim lelang yang **akan datang** atau **sedang berlangsung** (sama
seperti Ikut Lelang); lelang yang sudah selesai tidak dikirim. `auction_date`
= jadwal mulai. Response kosong → aplikasi menampilkan ilustrasi
"Belum ada lelang saat ini" (berbeda dengan hasil pencarian/filter kosong).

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
      "image_url": "https://…",
      "created_at": "2026-11-28T09:15:00+07:00"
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
| `created_at` | string | Waktu lelang ditayangkan (ISO 8601); urutan **Terbaru** = `created_at` terbaru di atas |

## `GET /auctions/{auction_id}`

Halaman "Live Auction", dari atas:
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
    "auction_start": "2026-12-12T10:00:00+07:00",
    "auction_end": "2026-12-12T13:00:00+07:00",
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
| `auction_start`, `auction_end` | string | ISO 8601; tampil "12 Desember 2026, 10.00 - 13.00 WIB" |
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

## `GET /auction-sessions` (Ikut Lelang)

Tab **Ikut Lelang** menampilkan **jadwal sesi lelang**, bukan unit barang.
Satu sesi = satu acara lelang di satu cabang pada jam tertentu (berisi banyak
unit), jadi memakai endpoint sendiri, bukan `GET /auctions`.

```
Ikut Lelang ── pilih Mobil ──GET /auction-sessions?product_id=MM4──▶ Sedang Berlangsung + Akan Datang
            ── pilih Motor ──GET /auction-sessions?product_id=MM2──▶ …
            ── Elektronik ──▶ halaman "Fitur ini belum tersedia"
tap kartu ──▶ /auction-detail/{auction_id}
kartu berlangsung ── Ikut Lelang ──▶ /live-auction
```

Query: `product_id` (wajib) — `MM4` mobil, `MM2` motor.

Response (diurutkan server: `live` dulu, lalu `start_at` terdekat; sesi yang
sudah selesai tidak dikirim):

```json
{
  "reff_no": "…",
  "response": [
    {
      "session_id": "SES-MM4-001",
      "auction_id": "AUC-MM4-001",
      "product_id": "MM4",
      "product_name": "Mobil",
      "branch": { "code": "FTW", "name": "Mega Finance Fatmawati" },
      "start_at": "2026-12-07T15:00:00+07:00",
      "end_at": "2026-12-07T18:00:00+07:00",
      "status": "live",
      "image_url": "https://…"
    }
  ]
}
```

| Field | Tipe | Keterangan |
|---|---|---|
| `session_id` | string | ID sesi |
| `auction_id` | string | Lelang yang dibuka saat kartu diklik (`GET /auctions/{auction_id}`) |
| `product_id` | string | `MM4` / `MM2` |
| `product_name` | string | Label jenis produk di kartu |
| `branch.code` / `branch.name` | string | Cabang penyelenggara |
| `start_at` / `end_at` | string | ISO 8601; kartu menampilkan tanggal + jam mulai–selesai |
| `image_url` | string \| null | Thumbnail kartu (foto utama lelang); `null` → ikon kategori |
| `status` | string | `live` (Sedang Berlangsung) / `upcoming` (Akan Datang); dihitung dari jam server |

Tombol Ikut Lelang (→ Live Auction) aktif hanya untuk `live`; `upcoming` tampil "Belum Dimulai".
`400` bila `product_id` kosong.

## Data mock

- `MM4` → 6 lelang mobil, `MM2` → 6 lelang motor (`auction_mock_api.dart`).
- Tanpa `product_id` → semua; `product_id` lain → `[]`.
- Detail tersedia untuk ke-12 lelang; id lain → 404.
- `GET /auction-sessions`: `MM4` → 2 berlangsung + 3 akan datang, `MM2` → 1 + 2.
  Jam dibuat relatif terhadap waktu sekarang (sesi berlangsung mulai 1 jam lalu,
  durasi 3 jam), jadi status selalu sesuai.
