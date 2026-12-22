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
                     │           tombol Lanjut aktif ──▶ Informasi Alamat (kosong,
                     │           diisi user) ──▶ Data Bank ──▶ Review
                     └── error (422 / 409 KTP_ALREADY_USED) ──▶ popup Kesalahan; foto
                                 kembali ke foto terakhir yang berhasil dibaca (atau
                                 kosong), form tetap terkunci
```

Foto ulang memanggil OCR lagi dan menimpa isi form dengan hasil terbaru.

Langkah verifikasi (stepper): **Verifikasi KTP → Informasi Alamat → Informasi
Data Bank → Review Informasi Data**. Verifikasi wajah sudah dihapus.

- NIK (`id`) wajib 16 digit angka. Bila tidak, aplikasi menganggap foto salah
  baca: popup Kesalahan dan user diminta foto ulang (`ScanKtpUseCase`).
- Hasil OCR disimpan di `KycDraftStore` selama alur verifikasi, tapi **tidak**
  dipakai mengisi halaman Informasi Alamat: alamat domisili bisa berbeda dengan
  alamat KTP, jadi halaman itu kosong saat pertama dibuka (lihat
  [Informasi Alamat](#informasi-alamat--regions)).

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
    "name": "John Doe",
    "id": "3174015503950001",
    "pob": "Jakarta",
    "dob": "15-03-1995",
    "gender": "PEREMPUAN",
    "address": "Jakarta",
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

`reff_no` hanya ada di luar `response` (ID pelacakan request).

| Field | Tipe | Di aplikasi |
|---|---|---|
| `id` | string, wajib, 16 digit | **NIK** — ditampilkan terkunci (tidak bisa diedit) |
| `name` | string \| null | Nama Lengkap Sesuai KTP |
| `pob` | string \| null | Tempat Lahir |
| `dob` | string `DD-MM-YYYY` \| null | Tanggal Lahir |
| `gender` | `LAKI-LAKI` \| `PEREMPUAN` \| null | Jenis Kelamin |
| `work` | string \| null | Pekerjaan |
| `nationality` | `WNI` \| `WNA` \| null | Kewarganegaraan |
| `address`, `neighborhood_unit` (RT), `community_unit` (RW), `province`, `city`, `district` (kecamatan), `village` (kelurahan) | string \| null | Disimpan di `KtpData`, tidak mengisi Informasi Alamat |
| `religion`, `marital_status` | string \| null | Disimpan di `KtpData`, belum ditampilkan |

Field selain `id` boleh `null` bila tidak terbaca; user mengisinya manual.

Error

| Status | `code` | Kapan |
|---|---|---|
| 422 | — | `image_base64` kosong / bukan base64 (`errors.image_base64`) |
| 409 | `KTP_ALREADY_USED` | NIK pada KTP sudah pernah dipakai untuk verifikasi akun |

`KTP_ALREADY_USED` (di OCR maupun submit) tampil sebagai popup Kesalahan
berisi `message` dari backend, yang diharapkan: *KTP sudah pernah digunakan.
Silakan gunakan KTP lain atau hubungi kantor Mega Finance terdekat.* Di halaman
KTP, foto kembali ke foto terakhir yang berhasil dibaca dan form tetap terkunci.

## Skenario mock

| Input | Hasil |
|---|---|
| Foto KTP dari kamera / galeri | 200 setelah ±1,5 detik — data contoh di atas (John Doe, NIK `3174015503950001`) |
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
    { "bank_code": "037", "bank_name": "BANK ARTHA GRAHA" },
    { "bank_code": "014", "bank_name": "BANK MEGA" }
  ]
}
```

- Dropdown menampilkan `bank_name`; nama yang sama (mis. BANK MEGA 014 & 426)
  tampil sekali. `bank_code` dikirim ke cek rekening & submit, `bank_name`
  dikirim sebagai `bank_name` saat submit.
- Wajib cek rekening atau tidak diatur **Firebase Remote Config**
  `is_required_check_account_no` (bool, sama untuk semua bank, default `false`):
  - `true` → tombol **Cek Rekening** tampil, field Atas Nama nonaktif dan
    terisi dari hasil cek rekening (wajib dicek sebelum Lanjut);
  - `false` → tombol Cek Rekening disembunyikan, Atas Nama diisi manual
    (wajib).
  - Dibaca saat halaman dibuka; nilai baru dari console berlaku setelah
    fetch berikutnya (dev: setiap buka aplikasi, prod: maks. 1 jam).
- Spasi di akhir nilai dari backend di-trim.
- Mock: 37 bank sesuai contoh (`kyc_mock_banks.dart`).

## Informasi Alamat & `/regions/*`

Halaman Informasi Alamat kosong saat pertama dibuka setelah Verifikasi KTP.
Isian terakhir dipulihkan bila halaman dibuka lagi (kembali dari Data Bank /
"Ubah" di Review); mode Ubah Alamat (profil) terisi dari `GET /profile`.

Field (semua wajib, divalidasi saat Lanjut/Simpan): Alamat, RT & RW (tepat 3
digit, mis. `001`), Provinsi → Kota → Kecamatan → Kelurahan (dropdown
bertingkat), **Kode Pos** (tepat 5 digit).

Induk wajib, jadi ditulis di **path** (satu tingkat nesting per request).
Query dipakai untuk parameter opsional (mis. `?search=` bila nanti ada).

| Endpoint | Item `response` |
|---|---|
| `GET /regions/provinces` | `{ "id": "31", "name": "DKI JAKARTA" }` |
| `GET /regions/provinces/{province_id}/cities` | `{ "id": "3171", "name": "KOTA JAKARTA SELATAN" }` |
| `GET /regions/cities/{city_id}/districts` | `{ "id": "317101", "name": "SETIABUDI" }` |
| `GET /regions/districts/{district_id}/villages` | `{ "id": "3171011001", "name": "KARET", "postal_code": "12920" }` |

ID induk tidak dikenal → **404**.

- Dropdown tingkat bawah aktif setelah tingkat atasnya dipilih; mengganti
  pilihan mengosongkan tingkat di bawahnya lalu memuat daftar berikutnya.
- Memilih kelurahan mengisi **Kode Pos** dari `postal_code` (tetap bisa diubah).
- Selama memuat daftar → loading layar penuh (`AppLoading`, sama seperti login).
- Gagal memuat → hint "Daftar … gagal dimuat" + tombol **Muat ulang**.
- Daftar disimpan di memori per induk selama aplikasi berjalan.
- Mode Ubah Alamat mencocokkan nama wilayah dari profil (tanpa beda huruf
  besar/kecil) ke daftar.
- Mock (`kyc_mock_regions.dart`): DKI Jakarta, Jawa Barat, Banten dengan
  beberapa kota/kecamatan/kelurahan contoh. Induk tidak dikenal → 404.

## `POST /profile/verify-data` (dulu `POST /kyc/submit`)

**Backend asli, tanpa mock.** Body di bawah masih bentuk aplikasi; backend
akan menyesuaikan (saat ini backend baru menerima `full_name`, `birth_place`,
`birth_date`, `gender`, `full_address` dan membalas `{full_name, is_complete,
next_step}` — semua field respons dibaca opsional).

Dikirim dari tombol **Verifikasi Akun** di halaman Review (loading layar
penuh). Nama & format field data KTP mengikuti respons OCR.

```json
{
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
  "province_id": "31",
  "city_id": "3171",
  "district_id": "317101",
  "village_id": "3171011001",
  "postal_code": "12920",
  "bank_code": "009",
  "bank_name": "BANK BNI",
  "bank_account": "8760673566",
  "bank_account_name": "Jane Doe"
}
```

| Field | Sumber |
|---|---|
| `ktp_image_base64` | Foto KTP terakhir (base64, di-encode di isolate) |
| `id` … `nationality` | Halaman Verifikasi KTP (`gender` LAKI-LAKI/PEREMPUAN, `dob` DD-MM-YYYY) |
| `address` … `postal_code` | Halaman Informasi Alamat (`neighborhood_unit` = RT, `community_unit` = RW; `*_id` dari `/regions/*`, nama wilayah tidak dikirim) |
| `bank_*` | Halaman Informasi Data Bank (`bank_account_name` dari cek rekening, atau diisi manual bila cek rekening tidak diwajibkan) |

Respons sukses:

```json
{
  "reff_no": "…",
  "response": {
    "submission_id": "KYC-20261201-000123",
    "status": "VERIFIED",
    "message": "Verifikasi akun berhasil."
  }
}
```

- 200 → akun langsung terverifikasi (`kyc_status` `verified`, tanpa review),
  draft dikosongkan, lalu ke halaman "Verifikasi Akun Anda Berhasil".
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
kembali ke Review. "Verifikasi Akun" mengirim semua data ke `POST /profile/verify-data`.
