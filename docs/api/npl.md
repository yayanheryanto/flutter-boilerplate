# NPL — Beli NPL

Nomor Peserta Lelang (NPL) dibeli per jenis produk lelang. Satu pembelian bisa
berisi beberapa NPL Mobil (`MM4`) dan Motor (`MM2`) sekaligus.

```
Tab NPL ── "Beli NPL di sini" ──▶ /buy-npl ──GET /npl/products──▶ kartu Mobil & Motor
  tap kartu ──▶ bottom sheet jumlah (Simpan) ──▶ badge jumlah di kartu
  "Lanjut Pembayaran {total}" ──▶ /buy-npl-confirmation (pilih metode bayar)
```

## GET /npl/products

Response 200:
```json
{
  "reff_no": "…",
  "response": {
    "items": [
      { "product_id": "MM4", "name": "Mobil", "price": 5000000, "max_quantity": 10 },
      { "product_id": "MM2", "name": "Motor", "price": 1000000, "max_quantity": 10 }
    ]
  }
}
```

| Field | Keterangan |
|---|---|
| `product_id` | `MM4` mobil, `MM2` motor |
| `name` | Label kartu |
| `price` | Harga (deposit) per NPL, Rupiah |
| `max_quantity` | Jumlah maksimum per jenis per pembelian |

## Perilaku Halaman Beli NPL
- Kartu Mobil & Motor (ikon per `product_id`); loading → skeleton; gagal → Coba lagi.
- Tap kartu → bottom sheet **Beli NPL {nama}**: stepper jumlah (1 s.d. `max_quantity`),
  Harga per NPL, Subtotal, tombol **Simpan**.
  - Jenis yang sudah ada di keranjang bisa diturunkan ke 0 → tombol
    **Hapus dari Keranjang**.
- Kartu yang ada di keranjang: border kuning + badge jumlah di pojok kanan bawah.
- Tombol bawah **Lanjut Pembayaran {total}** muncul bila keranjang tidak kosong;
  total = Σ `price` × jumlah. Contoh: 3 NPL Motor → 3.000.000.
- Lanjut ke halaman konfirmasi (Total Tagihan + metode pembayaran).

> Belum termasuk: pembuatan order & pembayaran (`POST /npl/orders`), daftar NPL
> saya dari API. Keranjang hanya di memori halaman.

## Mock
- `GET /npl/products`: Mobil Rp5.000.000, Motor Rp1.000.000, maks. 10 per jenis.
