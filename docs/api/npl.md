# NPL — Beli NPL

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
  /buy-npl-success?order_id=… ──GET /npl/orders/{order_id}──▶ Pembelian NPL Berhasil + nomor NPL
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
        "name": "Jakarta Selatan",
        "schedules": [
          { "schedule_id": "SCH-MM4-JKS-20261215", "start_at": "2026-12-15T10:00:00+07:00" },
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
    "paid_at": null,
    "npls": []
  }
}
```

| Error 422 `code` | Arti |
|---|---|
| `EMPTY_ORDER` | `items` kosong |
| `INVALID_PAYMENT_METHOD` | Metode pembayaran tidak dikenal |
| `INVALID_ITEM` | Produk / cabang / jadwal tidak valid atau jumlah di luar 1–`max_quantity` |

## GET /npl/orders/{order_id}

Bentuk sama dengan respons `POST /npl/orders`. Setelah tagihan dibayar
(callback bank ke backend): `status: "paid"`, `paid_at` terisi, dan `npls` berisi
nomor NPL yang terbit:

```json
"npls": [
  { "npl_number": "48213097", "product_id": "MM4", "branch_name": "Jakarta Selatan", "schedule_start_at": "2026-12-15T10:00:00+07:00" }
]
```

| `status` | Arti |
|---|---|
| `pending` | Menunggu pembayaran VA; `npls` kosong |
| `paid` | Lunas; nomor NPL terbit |
| `expired` | Tagihan lewat batas bayar; pesanan batal |

404 bila `order_id` tidak dikenal.

## Perilaku Aplikasi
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

**Pembelian NPL Berhasil** — dibuka setelah tagihan `paid`; memuat
`GET /npl/orders/{order_id}` (loading; gagal → Coba lagi). Ikon centang, Total Dibayar, Metode, Waktu
Pembayaran, No. Pesanan, daftar **Nomor NPL** (salin per nomor); tombol / back →
Beranda.

## Mock
- `MM4`: Rp5.000.000 / NPL; Jakarta Selatan, Jakarta Timur, Bekasi, Tangerang, Bogor.
- `MM2`: Rp1.000.000 / NPL; Jakarta Selatan, Depok, Bekasi, Tangerang.
- Tiap cabang 2 jadwal: 5 hari lagi 10.00 & 12 hari lagi 13.00. Maks. 10 NPL per jadwal.
- `GET /payment-methods`: 6 VA (Mega, BCA, BRI, Mandiri, CIMB Niaga, DKI).
- `POST /npl/orders`: jeda 1,5 detik, pesanan `pending` + tagihan VA di mock
  pembayaran (`PaymentMockApi.create`, disambungkan di `mock_module`).
- Tagihan otomatis dianggap **dibayar 15 detik** setelah dibuat (lihat payment.md).
- `GET /npl/orders/{order_id}`: `paid` begitu tagihannya terbayar; saat itu nomor
  NPL 8 digit acak diterbitkan per NPL. Nomor ini juga diterima dialog NPL di
  **Ikut Lelang** (selain `12345678`) selama aplikasi berjalan.
