# API Verifikasi Akun (KYC)

Endpoint di `lib/features/kyc/data/datasources/kyc_endpoints.dart`, mock di
`lib/features/kyc/data/mock/kyc_mock_api.dart`. Format respons mengikuti
envelope `{ "reff_no", "response" }` seperti di [auth.md](auth.md).

## Alur Verifikasi KTP

```
Dashboard "Verifikasi" ──▶ Panduan Foto KTP ──▶ Verifikasi KTP
                                                   │
   Semua field & tombol Lanjut nonaktif; hanya "Ambil Foto" yang aktif
                                                   │
                       Ambil foto (kamera / galeri, maks. lebar 1600 px, JPEG 85)
                                                   │
                     POST /kyc/ktp/ocr  (foto dikirim sebagai base64)
                     ├── 200 ──▶ form terisi; NIK terkunci, field lain bisa diedit,
                     │           tombol Lanjut aktif
                     └── 422 ──▶ popup Kesalahan; foto kembali ke foto terakhir yang
                                 berhasil dibaca (atau kosong), form tetap terkunci
```

Foto ulang memanggil OCR lagi dan menimpa isi form dengan hasil terbaru.

## `POST /kyc/ktp/ocr`

Request — isi base64 murni, **tanpa** prefix `data:image/jpeg;base64,`:

```json
{ "image_base64": "/9j/4AAQSkZJRgABAQAAAQABAAD..." }
```

Respons `200`

```json
{
  "reff_no": "79465b44-3f8e-4b9c-b43b-1626cea61ee6",
  "response": {
    "nik": "3174012345670001",
    "name": "TESTING",
    "gender": "LAKI-LAKI",
    "birth_place": "JAKARTA",
    "birth_date": "1990-01-01",
    "occupation": "KARYAWAN SWASTA",
    "nationality": "WNI"
  }
}
```

| Field | Tipe | Keterangan |
|---|---|---|
| `nik` | string, wajib | 16 digit. Ditampilkan terkunci (tidak bisa diedit) |
| `name` | string \| null | Nama sesuai KTP |
| `gender` | `LAKI-LAKI` \| `PEREMPUAN` \| null | |
| `birth_place` | string \| null | |
| `birth_date` | string `YYYY-MM-DD` \| null | |
| `occupation` | string \| null | |
| `nationality` | `WNI` \| `WNA` \| null | |

Field selain `nik` boleh `null` bila tidak terbaca; user mengisinya manual.

Error

| Status | `code` | Kapan |
|---|---|---|
| 422 | — | `image_base64` kosong / bukan base64 (`errors.image_base64`) |
| 422 | `KTP_NOT_READABLE` | Foto buram, bukan KTP, atau tidak terbaca |

## Skenario mock

| Input | Hasil |
|---|---|
| Foto KTP dari kamera / galeri (≥ 20 KB) | 200 setelah ±1,5 detik — data contoh di atas |
| Gambar sangat kecil (< 20 KB, mis. screenshot kecil) | 422 `KTP_NOT_READABLE` — popup "Foto KTP tidak terbaca…" |

Mock selalu mengembalikan data yang sama, apa pun isi fotonya.
