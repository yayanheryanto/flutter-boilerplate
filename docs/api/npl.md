# NPL — Beli NPL

Nomor Peserta Lelang (NPL) dibeli per jenis produk (`MM4` mobil, `MM2` motor)
dan per lokasi lelang (cabang). Satu pembelian bisa berisi beberapa jenis dan
beberapa lokasi sekaligus.

```
Tab NPL ── "Beli NPL di sini" ──▶ /buy-npl  (kartu Mobil & Motor: statis)
  tap kartu ──GET /npl/products/{product_id}──▶ bottom sheet: lokasi lelang, jumlah, harga, subtotal
  Simpan ──▶ badge jumlah di kartu
  "Lanjut Pembayaran {total}" ──▶ /buy-npl-confirmation (pilih metode bayar)
```

## GET /npl/products/{product_id}

`product_id`: `MM4` (mobil) / `MM2` (motor).

Response 200:
```json
{
  "reff_no": "…",
  "response": {
    "product_id": "MM4",
    "price": 5000000,
    "max_quantity": 10,
    "branches": [
      { "code": "JKS", "name": "Jakarta Selatan" },
      { "code": "BKS", "name": "Bekasi" }
    ]
  }
}
```

| Field | Keterangan |
|---|---|
| `price` | Harga (deposit) per NPL, Rupiah |
| `max_quantity` | Jumlah maksimum per lokasi per pembelian |
| `branches` | Lokasi lelang yang bisa dipilih (`code`, `name`) |

Response 404: jenis NPL tidak ditemukan.

## Perilaku Halaman Beli NPL
- Kartu **Mobil** & **Motor** statis (tidak dari API).
- Tap kartu → bottom sheet **Beli NPL {Mobil/Motor}** memanggil
  `GET /npl/products/{product_id}`; loading → skeleton, gagal → Coba lagi.
- Isi sheet: dropdown **Lokasi Lelang** (`branches[].name`, wajib), stepper
  **Jumlah NPL** (1 s.d. `max_quantity`), Harga per NPL, Subtotal, tombol **Simpan**.
  - Membuka lagi kartu yang sudah dipilih → lokasi & jumlah terisi dari keranjang;
    mengganti lokasi menampilkan jumlah lokasi itu (atau 1).
  - Lokasi yang sudah di keranjang bisa diturunkan ke 0 → **Hapus dari Keranjang**.
- Keranjang per jenis + lokasi; badge kartu = total NPL jenis itu di semua lokasi.
- Tombol bawah **Lanjut Pembayaran {total}** (Σ harga × jumlah) muncul bila
  keranjang tidak kosong → halaman konfirmasi (Total Tagihan + metode pembayaran).

> Belum termasuk: pembuatan order & pembayaran (`POST /npl/orders` dengan
> `items: [{product_id, branch_code, quantity}]`), daftar NPL saya dari API.

## Mock
- `MM4`: Rp5.000.000 / NPL; Jakarta Selatan, Jakarta Timur, Bekasi, Tangerang, Bogor.
- `MM2`: Rp1.000.000 / NPL; Jakarta Selatan, Depok, Bekasi, Tangerang.
- Maks. 10 NPL per lokasi; `product_id` lain → 404.
