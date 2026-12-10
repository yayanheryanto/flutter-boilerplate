# Payment — Tagihan Virtual Account

Pembayaran adalah resource sendiri. Fitur yang menagih (mis. `POST /npl/orders`)
membuat tagihan VA dan mengembalikan `payment_id`; aplikasi lalu membuka halaman
**Cara Pembayaran** untuk tagihan itu.

```
/payment-guide?payment_id={payment_id}
  GET /payments/{payment_id} ──▶ batas bayar, bank + nomor VA (Salin), total (Salin), panduan per kanal
  status pending: cek otomatis tiap 5 detik + tombol "Cek Status Pembayaran"
  status paid   ──▶ toast "Pembayaran berhasil" → halaman sesuai `reference.type`
  status expired ──▶ banner merah "Tagihan kedaluwarsa" + tombol "Kembali ke Beranda"
```

## GET /payments/{payment_id}

```json
{
  "reff_no": "…",
  "response": {
    "payment_id": "PAY-1765337000000-1",
    "status": "pending",
    "payment_method": { "id": "bca_va", "name": "BCA Virtual Account" },
    "bank_name": "BCA",
    "va_number": "390112345678",
    "amount": 8000000,
    "expired_at": "2026-12-11T10:05:00+07:00",
    "paid_at": null,
    "reference": { "type": "npl_order", "id": "ORD-NPL-1765337000000-1" },
    "instructions": [
      {
        "title": "ATM BCA",
        "steps": [
          "Masukkan kartu ATM dan PIN **BCA** Anda",
          "Pilih menu **Transaksi Lainnya** lalu **Transfer**",
          "Masukkan nomor virtual account di atas"
        ]
      },
      { "title": "Mobile Banking BCA", "steps": ["…"] }
    ]
  }
}
```

| Field | Keterangan |
|---|---|
| `status` | `pending` / `paid` / `expired` |
| `bank_name` | Nama bank untuk judul panduan (ATM / Mobile / Internet Banking {bank}) |
| `va_number` | Nomor virtual account yang ditransfer |
| `amount` | Nominal yang harus dibayar (Rupiah) |
| `expired_at` | Batas waktu bayar |
| `paid_at` | Waktu lunas (null bila belum) |
| `reference.type` / `id` | Pemilik tagihan; menentukan halaman setelah lunas |
| `instructions[]` | Panduan bayar per kanal (`title`, `steps`); markup `**tebal**`, `[[tautan]]`; bagian pertama terbuka otomatis |

Setelah lunas → halaman sukses bersama `/payment-success?type={reference.type}`
(animasi Lottie `assets/animations/success.json`, tanpa request; back → Beranda).
Isinya mengikuti jenis tagihan:

| `reference.type` | `id` | Judul | Tombol |
|---|---|---|---|
| `npl_order` | `order_id` pesanan NPL | Pembelian NPL Berhasil | **Lihat NPL Aktif** → `/dashboard?tab=npl&npl_tab=active` |
| `auction_settlement` | id pelunasan lelang (alur belum dibuat) | Pelunasan Berhasil | **Lihat Transaksi** → `/dashboard?tab=transaction` |
| lainnya | — | Pembayaran Berhasil | **Kembali ke Beranda** |

Tujuan setelah lunas sengaja diambil dari `reference` (data backend), bukan dari
parameter URL, supaya tetap benar walau halaman dibuka dari notifikasi, riwayat
atau daftar tagihan aktif yang hanya tahu `payment_id`.

404 bila `payment_id` tidak dikenal.

> Status `paid` diisi backend dari callback bank, bukan dari aplikasi. Aplikasi
> hanya membaca statusnya (polling ringan selama halaman terbuka). Push
> notification "Pembayaran berhasil" bisa menyusul agar tidak perlu polling.

## POST /payments/{payment_id}/simulate-paid  (sandbox/staging saja)

Meniru "simulate payment" payment gateway: tandai tagihan lunas tanpa transfer.
Respons sama dengan `GET /payments/{payment_id}` (status `paid`). 422
`PAYMENT_EXPIRED` bila tagihan sudah kedaluwarsa. **Tidak ada di production**;
di aplikasi tombolnya hanya muncul saat mock.

## Perilaku Aplikasi
- Back: dibuka dengan push (tombol **Bayar** di tab Tagihan) → kembali ke tab itu;
  dibuka dengan `go` dari alur beli → **Beranda** (tagihan tetap tersimpan di backend).
- Panduan per kanal dari `instructions` di respons tagihan. Tanpa `payment_id`
  (alur lama / dummy pelunasan) hanya kartu bank statis, tanpa panduan.

## Mock
- Tagihan dibuat oleh mock fitur lain lewat `PaymentMockApi.create` (dengan
  `referenceType` & `referenceId`, mis. `npl_order` + `order_id`).
- Prefix VA per bank: Mega `8899`, BCA `3901`, BRI `2620`, Mandiri `8960`,
  CIMB Niaga `7015`, DKI `9300`, diikuti 8 digit acak.
- Tagihan tetap **`pending`** sampai disimulasikan bayar: tombol **Simulasi
  Bayar (mock)** di halaman Cara Pembayaran (hanya tampil saat `USE_MOCK`)
  memanggil `POST /payments/{payment_id}/simulate-paid` → `paid` → halaman
  sesuai `reference`. Membuka halaman / Cek Status saja tidak mengubah status
  ("Pembayaran belum diterima").
- Batas bayar default 24 jam; lewat dan belum dibayar → `expired`.
- `instructions`: ATM / Mobile Banking / Internet Banking {bank_name}.
