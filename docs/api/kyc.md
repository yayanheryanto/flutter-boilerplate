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
| 409 | `KTP_ALREADY_USED` | NIK pada KTP sudah pernah dipakai untuk verifikasi akun |

`KTP_ALREADY_USED` (di OCR maupun submit) selalu tampil sebagai popup
Kesalahan dengan teks baku: *KTP sudah pernah digunakan. Silakan gunakan KTP
lain atau hubungi kantor Mega Finance terdekat.* Di halaman KTP, foto kembali
ke foto terakhir yang berhasil dibaca dan form tetap terkunci.

## Skenario mock

| Input | Hasil |
|---|---|
| Foto KTP dari kamera / galeri (≥ 20 KB) | 200 setelah ±1,5 detik — data contoh di atas (John Doe, NIK `3174015503950001`) |
| Gambar sangat kecil (< 20 KB, mis. screenshot kecil) | 422 `KTP_NOT_READABLE` — popup "Foto KTP tidak terbaca…" |
| Foto KTP lagi setelah pernah submit berhasil (NIK `3174015503950001`) | 409 `KTP_ALREADY_USED` — popup "KTP sudah pernah digunakan…" |

Daftar NIK terpakai di mock hanya di memori: hilang saat aplikasi ditutup.

Mock selalu mengembalikan data yang sama, apa pun isi fotonya.

## `POST /kyc/bank/inquiry`

Dipanggil dari tombol **Cek Rekening** di suffix field Nomor Rekening
(loading layar penuh). Lanjut hanya bisa setelah rekening berhasil dicek. NIK diambil dari langkah Verifikasi KTP.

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
  (read-only). `rc`/`rcdesc` hanya data dari
  penyedia, tidak dipakai untuk menentukan berhasil/gagal.
- HTTP error → popup Kesalahan berisi `message` dari server, mis. 404
  `BANK_ACCOUNT_NOT_FOUND` (rekening tidak ditemukan).
- Mengganti bank atau nomor rekening mengosongkan Atas Nama; rekening harus
  dicek ulang. Lanjut tanpa cek → "Silakan cek rekening terlebih dahulu".

Pilihan bank diambil dari `GET /kyc/banks` (di bawah).

| Input (`bank_account`) | Hasil mock |
|---|---|
| Nomor 6–20 digit lainnya | 200, Atas Nama **Jane Doe** (±1,2 detik) |
| `0000000000` | 404 `BANK_ACCOUNT_NOT_FOUND` — popup "Rekening tidak ditemukan…" |
| `9999999999` | 500 — popup error server |
| NIK bukan 16 digit / kode bank bukan 3 digit / rekening < 6 digit | 422 |

## `GET /kyc/banks`

Dimuat saat halaman Informasi Data Bank dibuka. Hasil disimpan di memori
(`KycRepositoryImpl`), jadi tidak dimuat ulang saat halaman dibuka lagi.
Selama memuat, dropdown nonaktif ("Memuat daftar bank…"); bila gagal muncul
tombol **Muat ulang**.

```json
{
  "reff_no": "23112121044510651700575485295",
  "response": [
    { "bank_code": "037", "bank_code_name": "037 - BANK ARTHA GRAHA", "bank_name_only": "BANK ARTHA GRAHA" },
    { "bank_code": "014", "bank_code_name": "014 - BANK MEGA", "bank_name_only": "BANK MEGA" }
  ]
}
```

- Dropdown menampilkan `bank_code_name` (ada nama bank yang sama dengan kode
  berbeda, mis. BANK MEGA 014 & 426). `bank_code` dikirim ke cek rekening &
  submit, `bank_name_only` dikirim sebagai `bank_name` saat submit.
- Spasi di akhir nilai dari backend di-trim.
- Mock: 37 bank sesuai contoh (`kyc_mock_banks.dart`).

## `POST /kyc/submit`

Dikirim dari tombol **Verifikasi Akun** di halaman Review (loading layar
penuh). Nama & format field data KTP mengikuti respons OCR.

```json
{
  "ocr_reff_no": "23112101101700576203991",
  "ktp_image_base64": "/9j/4AAQ...",
  "id": "3174015503950001",
  "name": "John Doe",
  "gender": "LAKI-LAKI",
  "pob": "Jakarta",
  "dob": "15-03-1995",
  "work": "Karyawan Swasta",
  "nationality": "WNI",
  "address": "Jl. Contoh No. 1",
  "neighborhood_unit": "002",
  "community_unit": "007",
  "province": "DKI Jakarta",
  "city": "Jakarta Selatan",
  "district": "Setiabudi",
  "village": "Karet",
  "bank_code": "009",
  "bank_name": "BANK BNI",
  "bank_account": "8760673566",
  "bank_account_name": "Jane Doe",
  "bank_inquiry_trxid": "BJC340060020230619221731"
}
```

| Field | Sumber |
|---|---|
| `ocr_reff_no` | `reff_no` respons OCR KTP |
| `ktp_image_base64` | Foto KTP terakhir (base64, di-encode di isolate) |
| `id` … `nationality` | Halaman Verifikasi KTP (`gender` LAKI-LAKI/PEREMPUAN, `dob` DD-MM-YYYY) |
| `address` … `village` | Halaman Informasi Alamat (`neighborhood_unit` = RT, `community_unit` = RW) |
| `bank_*` | Halaman Informasi Data Bank (`bank_inquiry_trxid` = `trxid` cek rekening) |

Respons sukses:

```json
{
  "reff_no": "…",
  "response": {
    "submission_id": "KYC-20261201-000123",
    "status": "WAITING_VERIFICATION",
    "message": "Data verifikasi berhasil dikirim dan sedang diproses."
  }
}
```

- 200 → draft dikosongkan, lalu ke halaman Akun Diproses.
- 409 `KTP_ALREADY_USED` → popup "KTP sudah pernah digunakan…" (lihat OCR).
- Error → popup Kesalahan berisi `message` dari server.
- Mock: field wajib kosong / NIK bukan 16 digit / `dob` bukan DD-MM-YYYY /
  rekening tidak valid → 422; selain itu 200 setelah ±2 detik.

> Format request & respons submit masih usulan (belum ada kontrak backend).

## Review Informasi Data

Halaman terakhir berisi tiga item: **Verifikasi KTP**, **Informasi Pribadi**
(halaman Informasi Alamat), dan **Informasi Data Bank**. Item dibuka dengan
`?edit=1` (`KycEditMode`): isian terakhir dari `KycDraftStore` sudah terisi
(foto KTP & hasil OCR tidak perlu diulang), dan tombol Lanjut menyimpan lalu
kembali ke Review. "Verifikasi Akun" mengirim semua data ke `POST /kyc/submit`.
