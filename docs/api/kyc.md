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
                     │           tombol Lanjut aktif ──▶ Informasi Alamat (alamat terisi
                     │           otomatis dari OCR) ──▶ Data Bank ──▶ Review
                     └── 422 ──▶ popup Kesalahan; foto kembali ke foto terakhir yang
                                 berhasil dibaca (atau kosong), form tetap terkunci
```

Foto ulang memanggil OCR lagi dan menimpa isi form dengan hasil terbaru.

Langkah verifikasi (stepper): **Verifikasi KTP → Informasi Alamat → Informasi
Data Bank → Review Informasi Data**. Verifikasi wajah sudah dihapus.

- NIK (`id`) wajib 16 digit angka. Bila tidak, aplikasi menganggap foto salah
  baca: popup Kesalahan dan user diminta foto ulang (`ScanKtpUseCase`).
- Hasil OCR disimpan di `KycDraftStore` selama alur verifikasi. Halaman
  Informasi Alamat mengisi **Alamat, RT, RW, Provinsi (`province`), Kota
  (`city`), Kecamatan (`district`), Kelurahan (`village`)** dari data ini; semua
  tetap bisa diedit. Nilai wilayah yang belum ada di daftar pilihan ditambahkan
  ke daftar agar tetap terpilih.

## `POST /kyc/ktp/ocr`

Request — isi base64 murni, **tanpa** prefix `data:image/jpeg;base64,`:

```json
{ "image_base64": "/9j/4AAQSkZJRgABAQAAAQABAAD..." }
```

Respons `200`

```json
{
  "reff_no": "23112121151310651700576113269",
  "response": {
    "reff_no": "23112101101700576203991",
    "name": "John Doe",
    "id": "3174015503950001",
    "pob": "PT Mega Finance",
    "dob": "15-03-1995",
    "gender": "PEREMPUAN",
    "address": "PT Mega Finance",
    "neighborhood_unit": "002",
    "community_unit": "007",
    "village": "UTARA",
    "district": "YORAN BARU",
    "religion": "ISLAM",
    "marital_status": "BELUM KAWIN",
    "work": "PELAJAR/MAHASISWA",
    "city": "JAKARTA SELATAN",
    "province": "DKI Jakarta",
    "nationality": "WNI"
  }
}
```

`reff_no` di luar = ID pelacakan request (envelope); `reff_no` di dalam
`response` = nomor referensi hasil OCR.

| Field | Tipe | Di aplikasi |
|---|---|---|
| `reff_no` | string \| null | Disimpan (`KtpData.reffNo`) untuk proses berikutnya |
| `id` | string, wajib, 16 digit | **NIK** — ditampilkan terkunci (tidak bisa diedit) |
| `name` | string \| null | Nama Lengkap Sesuai KTP |
| `pob` | string \| null | Tempat Lahir |
| `dob` | string `DD-MM-YYYY` \| null | Tanggal Lahir |
| `gender` | `LAKI-LAKI` \| `PEREMPUAN` \| null | Jenis Kelamin |
| `work` | string \| null | Pekerjaan |
| `nationality` | `WNI` \| `WNA` \| null | Kewarganegaraan |
| `address`, `neighborhood_unit` (RT), `community_unit` (RW), `province`, `city`, `district` (kecamatan), `village` (kelurahan) | string \| null | Mengisi halaman **Informasi Alamat** |
| `religion`, `marital_status` | string \| null | Disimpan di `KtpData`, belum ditampilkan |

Field selain `id` boleh `null` bila tidak terbaca; user mengisinya manual.

Error

| Status | `code` | Kapan |
|---|---|---|
| 422 | — | `image_base64` kosong / bukan base64 (`errors.image_base64`) |
| 422 | `KTP_NOT_READABLE` | Foto buram, bukan KTP, atau tidak terbaca |

## Skenario mock

| Input | Hasil |
|---|---|
| Foto KTP dari kamera / galeri (≥ 20 KB) | 200 setelah ±1,5 detik — data contoh di atas (John Doe, NIK `3174015503950001`) |
| Gambar sangat kecil (< 20 KB, mis. screenshot kecil) | 422 `KTP_NOT_READABLE` — popup "Foto KTP tidak terbaca…" |

Mock selalu mengembalikan data yang sama, apa pun isi fotonya.
