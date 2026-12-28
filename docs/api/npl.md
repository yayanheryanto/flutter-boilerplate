# NPL — Beli NPL

> **Menu NPL sedang disembunyikan** dari bottom navigation dashboard. Kode fitur
> (`lib/features/npl`) tetap ada; `/dashboard?tab=npl` membuka Beranda.

Nomor Peserta Lelang (NPL) dibeli per jenis produk (`MM4` mobil, `MM2` motor),
lokasi lelang (cabang) dan tanggal lelang. Satu pembelian bisa berisi beberapa
jenis, lokasi & tanggal sekaligus.

```
Tab NPL ── "Beli NPL di sini" ──▶ /buy-npl  (kartu Mobil & Motor: statis)
  tap kartu ──GET /npl/products/{product_id}──▶ bottom sheet: lokasi, tanggal, jumlah, harga, subtotal
  Simpan ──▶ badge jumlah di kartu
  "Lanjut Pembayaran {total}" ──▶ /buy-npl-detail        Konfirmasi Pembelian NPL (per baris keranjang)
  "Lanjut Pembayaran Rp …"    ──▶ /buy-npl-confirmation  Total Tagihan + Metode Pembayaran
       pilih metode ──GET /payment-methods──▶ popup Metode Pembayaran
       centang S&K + "Bayar" ──POST /npl/orders (pending + tagihan VA)──▶
  /payment-guide?payment_id=…   Cara Pembayaran (payment.md)
       GET /payments/{payment_id} tiap 5 dtk / "Cek Status Pembayaran" → paid,
       reference { type: npl_order, id: order_id } ──▶
  /payment-success?type=npl_order ──▶ Pembelian NPL Berhasil (tanpa request) ──"Lihat NPL Aktif"──▶ /dashboard?tab=npl&npl_tab=active
```

## GET /npl/products/{product_id}

```json
{
  "reff_no": "…",
  "response": {
    "product_id": "MM4",
    "price": 5000000,
    "max_quantity": 10,
    "branches": [
      {
        "code": "JKS",
        "name": "Fatmawati",
        "schedules": [
          { "schedule_id": "SCH-MM4-JKS-20261215", "start_at": "2026-12-15T09:30:00+07:00" },
          { "schedule_id": "SCH-MM4-JKS-20261222", "start_at": "2026-12-22T13:00:00+07:00" }
        ]
      }
    ]
  }
}
```

| Field | Keterangan |
|---|---|
| `price` | Harga (deposit) per NPL, Rupiah |
| `max_quantity` | Jumlah maksimum per jadwal per pembelian |
| `branches[].code` / `name` | Lokasi lelang |
| `branches[].schedules[]` | Jadwal lelang di cabang itu (`schedule_id`, `start_at`) |

404 bila `product_id` tidak dikenal.

## GET /payment-methods

```json
{
  "reff_no": "…",
  "response": {
    "items": [
      { "id": "mega_va", "name": "Bank Mega Virtual Account", "logo_url": null },
      { "id": "bca_va", "name": "BCA Virtual Account", "logo_url": null }
    ]
  }
}
```

`logo_url` kosong → aplikasi memakai logo lokal per `id`
(`mega_va`, `bca_va`, `bri_va`, `mandiri_va`, `cimb_va`, `dki_va`).

## POST /npl/orders

Body:
```json
{
  "items": [
    { "product_id": "MM4", "branch_code": "JKS", "schedule_id": "SCH-MM4-JKS-20261215", "quantity": 1 },
    { "product_id": "MM2", "branch_code": "JKS", "schedule_id": "SCH-MM2-JKS-20261215", "quantity": 3 }
  ],
  "payment_method_id": "bca_va"
}
```

Response 200 — pesanan `pending` + tagihan VA (detail VA di `GET /payments/{payment_id}`):
```json
{
  "reff_no": "…",
  "response": {
    "order_id": "ORD-NPL-1765337000000-1",
    "payment_id": "PAY-1765337000000-1",
    "status": "pending",
    "total_amount": 8000000,
    "payment_method": { "id": "bca_va", "name": "BCA Virtual Account" },
    "expired_at": "2026-12-11T10:05:00+07:00",
    "paid_at": null,
    "items": [
      { "product_id": "MM4", "product_name": "Mobil", "branch_name": "Fatmawati", "schedule_start_at": "2026-12-15T09:30:00+07:00", "quantity": 1, "price": 5000000 },
      { "product_id": "MM2", "product_name": "Motor", "branch_name": "Fatmawati", "schedule_start_at": "2026-12-15T09:30:00+07:00", "quantity": 3, "price": 1000000 }
    ],
    "npls": []
  }
}
```

| Error 422 `code` | Arti |
|---|---|
| `EMPTY_ORDER` | `items` kosong |
| `INVALID_PAYMENT_METHOD` | Metode pembayaran tidak dikenal |
| `INVALID_ITEM` | Produk / cabang / jadwal tidak valid atau jumlah di luar 1–`max_quantity` |

## Status pesanan

Status pesanan mengikuti tagihannya (callback bank ke backend). Setelah `paid`,
`paid_at` terisi dan `npls` berisi nomor NPL yang terbit (dilihat lewat `GET /npls`):

```json
"npls": [
  { "npl_number": "48213097", "order_id": "ORD-NPL-…", "product_id": "MM4", "product_name": "Mobil", "branch_name": "Fatmawati", "schedule_start_at": "2026-12-15T09:30:00+07:00" }
]
```

| `status` | Arti |
|---|---|
| `pending` | Menunggu pembayaran VA; `npls` kosong |
| `paid` | Lunas; nomor NPL terbit |
| `expired` | Tagihan lewat batas bayar; pesanan batal |

## GET /npl/orders?status=&page=&per_page=

Daftar pesanan milik pengguna (terbaru dulu), elemen `items` berbentuk sama
dengan respons `POST /npl/orders`. Tab **Tagihan** memakai `status=pending`.

```json
{
  "reff_no": "…",
  "response": {
    "items": [ { "order_id": "…", "payment_id": "…", "status": "pending", "expired_at": "…", "items": [ … ], … } ],
    "pagination": { "page": 1, "per_page": 10, "total": 2, "has_more": false }
  }
}
```

## GET /npls?status=&page=&per_page=

Nomor NPL milik pengguna (urut jadwal terdekat). Tab **NPL Aktif** memakai
`status=active` = dari pesanan lunas dan jadwal lelangnya hari ini atau nanti.

```json
{
  "reff_no": "…",
  "response": {
    "items": [
      { "npl_number": "48213097", "order_id": "ORD-NPL-…", "product_id": "MM4", "product_name": "Mobil", "branch_name": "Fatmawati", "schedule_start_at": "2026-12-15T09:30:00+07:00" }
    ],
    "pagination": { "page": 1, "per_page": 10, "total": 3, "has_more": false }
  }
}
```

## Perilaku Aplikasi
**Tab NPL (dashboard)** — "Beli NPL di sini" + dua tab, masing-masing 10 per
halaman, infinite scroll, pull-to-refresh, skeleton saat muat awal, gagal → Coba
lagi; pindah tab memuat ulang tab tujuan.
- **Tagihan** (`GET /npl/orders?status=pending`): kartu per pesanan — blok per
  item ("Live Auction {product_name}": Jumlah NPL, Lokasi, Tanggal Lelang, Waktu
  Lelang; dipisah garis), kotak biru Bayar sebelum + Total Tagihan, hitung mundur
  "Bayar dalam hh:mm:ss dengan {metode}", tombol **Bayar** → Cara Pembayaran
  (`?payment_id=`). Kembali dari sana → kedua tab dimuat ulang.
- **NPL Aktif** (`GET /npls?status=active`): kartu per NPL — "Live Auction
  {product_name}", Nomor NPL, Lokasi, Tanggal & Waktu Lelang, lalu "Lelang dalam
  hh:mm:ss" (lebih dari sehari: "N hari hh:mm:ss") hingga `schedule_start_at`.
  Tombol **Pakai NPL** nonaktif sebelum jadwal; setelah lelang dimulai teks
  menjadi "Lelang sedang berlangsung" dan tombol membuka tab Ikut Lelang.
- Kosong: "Belum ada tagihan" / "Belum ada NPL aktif".

**Beli NPL**
- Kartu Mobil & Motor statis. Tap → bottom sheet memanggil `GET /npl/products/{product_id}`
  (skeleton; gagal → Coba lagi).
- Sheet: **Lokasi Lelang** (dropdown cabang), **Tanggal Lelang** (dropdown jadwal
  cabang itu, aktif setelah lokasi dipilih), **Jumlah NPL** (1–`max_quantity`),
  Harga per NPL, Subtotal, **Simpan** (aktif bila lokasi & tanggal dipilih).
- Keranjang per jenis + jadwal; membuka lagi kartu mengisi pilihan dari keranjang;
  jadwal yang sudah di keranjang bisa diturunkan ke 0 → **Hapus dari Keranjang**.
- Badge kartu = total NPL jenis itu; tombol **Lanjut Pembayaran {total}**.

**Konfirmasi Pembelian NPL** — kartu per baris keranjang: ikon + jenis, Lokasi
Lelang, Kode Cabang, Tanggal Lelang, Waktu Lelang, Jumlah NPL, Harga per NPL,
Subtotal (kuning); tombol **Lanjut Pembayaran Rp {total}**.

**Pembayaran** — Total Tagihan; **Metode Pembayaran** membuka popup daftar metode
(dari API, skeleton saat memuat); centang **syarat dan ketentuan EMAS**; **Bayar**
aktif bila metode dipilih & S&K dicentang, loading selama proses; gagal → toast.
Berhasil membuat pesanan → **Cara Pembayaran** (menggantikan alur beli, jadi back
tidak membuat pesanan ganda) — lihat [payment.md](payment.md).

**Pembelian NPL Berhasil** — halaman sukses pembayaran bersama
(`/payment-success?type=npl_order`, lihat payment.md), dibuka setelah tagihan
`paid`; tanpa request: animasi Lottie centang, "Pembelian NPL Berhasil", info
bahwa nomor NPL bisa dilihat di NPL Aktif. Tombol **Lihat NPL Aktif** → `/dashboard?tab=npl&npl_tab=active`;
back → Beranda.

## Mock
- `MM4`: Rp5.000.000 / NPL; Jakarta Selatan, Jakarta Timur, Bekasi, Tangerang, Bogor.
- `MM2`: Rp1.000.000 / NPL; Jakarta Selatan, Depok, Bekasi, Tangerang.
- Tiap cabang 2 jadwal: 5 hari lagi 10.00 & 12 hari lagi 13.00. Maks. 10 NPL per jadwal.
- `GET /payment-methods`: 6 VA (Mega, BCA, BRI, Mandiri, CIMB Niaga, DKI).
- `POST /npl/orders`: jeda 1,5 detik, pesanan `pending` + tagihan VA di mock
  pembayaran (`PaymentMockApi.create`, disambungkan di `mock_module`).
- Tagihan tetap `pending` sampai ditekan **Simulasi Bayar (mock)** di halaman
  Cara Pembayaran (lihat payment.md).
- Status pesanan mengikuti tagihannya; begitu `paid`, nomor NPL 8 digit acak
  diterbitkan per NPL (berlaku untuk semua endpoint pesanan/NPL).
- **Data awal** (sekali per app berjalan):
  - Tagihan 1: Mobil · Jakarta Selatan · 1 NPL, BCA VA, batas bayar 5 jam
  - Tagihan 2: Motor · Bekasi · 2 NPL + Mobil · Tangerang · 1 NPL, Mandiri VA, batas 20 jam
  - Pesanan lunas (Bank Mega): Mobil · Jakarta Timur · 2 NPL + Motor · Depok · 1 NPL
    → 3 NPL aktif
- Nomor NPL yang terbit (termasuk data awal) juga diterima dialog NPL di
  **Ikut Lelang** (selain `12345678`) selama aplikasi berjalan.
