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

## `POST /kyc/bank/inquiry`

Cek rekening di halaman **Informasi Data Bank** saat tombol Lanjut ditekan
(loading layar penuh). NIK diambil dari langkah Verifikasi KTP.

Request:

```json
{ "nik": "1234567890123458", "bank_code": "014", "bank_account": "8760673566" }
```

Respons sukses:

```json
{
  "reff_no": "23112121151310651700576113269",
  "response": {
    "trxid": "BJC340060020230619221731",
    "trxdate": "2023-06-19 22:30:56",
    "partnerid": "MF",
    "productid": "002",
    "customerid": "34040764",
    "extendinfo": "{...}",
    "customername": "Jane Doe",
    "totalamount": "",
    "additionaldata_new": "",
    "rc": "00",
    "rcdesc": "Sukses",
    "trackingref": "MF20230608130746",
    "terminalid": "IDS1",
    "signature": "c3ee41ff6f6ed75189d2f850ac67647e355db15f"
  }
}
```

- HTTP 200 → rekening valid; `customername` mengisi field **Atas Nama**
  (read-only), lalu lanjut ke Review. `rc`/`rcdesc` hanya data dari
  penyedia, tidak dipakai untuk menentukan berhasil/gagal.
- HTTP error → popup Kesalahan berisi `message` dari server, mis. 404
  `BANK_ACCOUNT_NOT_FOUND` (rekening tidak ditemukan).
- Mengganti bank atau nomor rekening mengosongkan Atas Nama; rekening dicek
  ulang saat Lanjut.

Daftar bank (`Bank.all`, kode BI): 014 BCA, 008 Mandiri, 002 BRI, 009 BNI,
451 BSI, 022 CIMB Niaga, 013 Permata, 011 Danamon, 200 BTN.

| Input (`bank_account`) | Hasil mock |
|---|---|
| Nomor 6–20 digit lainnya | 200, Atas Nama **Jane Doe** (±1,2 detik) |
| `0000000000` | 404 `BANK_ACCOUNT_NOT_FOUND` — popup "Rekening tidak ditemukan…" |
| `9999999999` | 500 — popup error server |
| NIK bukan 16 digit / kode bank bukan 3 digit / rekening < 6 digit | 422 |

## Review Informasi Data

Halaman terakhir menampilkan isian dari `KycDraftStore` per kategori form:

| Kategori | Isi |
|---|---|
| Data KTP | Foto KTP, NIK, Nama Lengkap, Jenis Kelamin, Tempat/Tanggal Lahir, Pekerjaan, Kewarganegaraan |
| Informasi Alamat | Alamat, RT/RW, Provinsi, Kota/Kabupaten, Kecamatan, Kelurahan/Desa |
| Informasi Data Bank | Bank, Nomor Rekening, Atas Nama |

Tombol **Ubah** di tiap kategori membuka halaman form dengan `?edit=1`
(`KycEditMode`): isian terakhir dipulihkan (foto KTP & hasil OCR tidak perlu
diulang), dan tombol Lanjut menyimpan lalu kembali ke Review. "Verifikasi Akun"
mengosongkan draft lalu ke halaman Akun Diproses (endpoint submit belum ada).
