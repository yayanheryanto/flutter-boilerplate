# API Profil

Endpoint di `lib/features/profile/data/datasources/profile_endpoints.dart`,
mock di `lib/features/profile/data/mock/profile_mock_api.dart`. Format respons
mengikuti envelope `{ "reff_no", "response" }` seperti di [auth.md](auth.md).

## `GET /profile`

Sumber data akun **dan status verifikasi akun** (`kyc_status`). Dipanggil
saat:

- halaman **Pengaturan Profil** dibuka (bisa tarik untuk memuat ulang);
- dashboard dibuka, pull-to-refresh, dan aplikasi kembali dari background —
  untuk kartu status verifikasi.

Hasil terakhir disimpan di perangkat (Hive `cache_box`, key `profile`) agar
dashboard bisa menampilkan status seketika / saat offline; cache hanya dipakai
bila `user_id`-nya sama dengan user yang login. Nama & format field KTP/alamat
sama dengan OCR KTP dan submit verifikasi ([kyc.md](kyc.md)).

```json
{
  "reff_no": "…",
  "response": {
    "user_id": "usr_verified",
    "name": "John Doe",
    "email": "test@gmail.com",
    "phone": "081222222222",
    "account_status": "active",
    "kyc_status": "verified",
    "kyc_rejection_reason": null,
    "registered_as": "personal",
    "ktp": {
      "photo_url": null,
      "id": "3174015503950001",
      "name": "JOHN DOE",
      "gender": "LAKI-LAKI",
      "pob": "JAKARTA",
      "dob": "15-03-1995",
      "work": "KARYAWAN SWASTA",
      "nationality": "WNI"
    },
    "address": {
      "address": "JL. MERDEKA NO. 10",
      "neighborhood_unit": "002",
      "community_unit": "007",
      "province": "DKI JAKARTA",
      "city": "JAKARTA SELATAN",
      "district": "SETIABUDI",
      "village": "KARET"
    },
    "bank": {
      "bank_code": "009",
      "bank_name": "BANK BNI",
      "bank_account": "8760673566",
      "bank_account_name": "JOHN DOE"
    }
  }
}
```

Respons 200 (verifikasi ditolak):

```json
{
  "reff_no": "…",
  "response": {
    "user_id": "usr_kyc_rejected",
    "name": "Verifikasi Ditolak",
    "email": "ditolak@emas.id",
    "phone": "081244444444",
    "kyc_status": "rejected",
    "kyc_rejection_reason": "Foto KTP buram sehingga NIK tidak terbaca. Silakan foto ulang KTP Anda dengan pencahayaan yang cukup.",
    "registered_as": null,
    "ktp": null,
    "address": null,
    "bank": null
  }
}
```

### `account_status`

| Nilai | Arti |
|---|---|
| `active` | Akun aktif |
| `suspended` | Akun dibekukan **setelah login** (sesi masih aktif). Akun yang sudah dibekukan sebelum login ditolak `/auth/login` dengan 403 `ACCOUNT_SUSPENDED` |

Nilai lain / tidak ada → dianggap `active`.

### Akses menu lelang di dashboard (Mobil / Motor / Elektronik)

Dicek berurutan berdasarkan status terakhir dari `GET /profile`:

| Kondisi | Popup |
|---|---|
| `account_status` = `suspended` | Kesalahan: "Akun anda dibekukan, silahkan hubungi kantor Mega Finance terdekat" (sama seperti login) |
| `kyc_status` = `unverified` / `rejected` | "Anda tidak bisa menggunakan fitur ini, silahkan melakukan verifikasi terlebih dahulu" — tombol **Tutup** & **Verifikasi** (→ panduan foto KTP) |
| `kyc_status` = `pending` | "Verifikasi akun Anda sedang diproses…" — tombol Tutup |
| Status belum termuat | Muat ulang status + popup "coba lagi" |
| `verified` & `active` | Lanjut (Mobil/Motor → daftar lelang, Elektronik → halaman fitur belum tersedia) |

### `kyc_status`

| Nilai | Arti | Kartu di dashboard |
|---|---|---|
| `unverified` | Belum pernah submit verifikasi | "Verifikasi Akun Sekarang!" + tombol Verifikasi |
| `pending` | Sudah submit, menunggu review | "Verifikasi Sedang Diproses" (tanpa tombol) |
| `verified` | Lolos verifikasi | Disembunyikan |
| `rejected` | Ditolak | "Verifikasi Ditolak" + `kyc_rejection_reason` + tombol Verifikasi Ulang |

Nilai lain / tidak ada → dianggap `unverified`. Selama status pertama kali
dimuat (belum ada cache) kartu tampil sebagai skeleton.

Setelah `POST /kyc/submit` berhasil, aplikasi langsung menyimpan `pending` ke
cache sehingga dashboard menampilkan "sedang diproses" tanpa menunggu.

### Pemetaan ke halaman Pengaturan Profil

| Bagian di halaman | Sumber |
|---|---|
| Informasi Akun | `email`, `phone` |
| Informasi Profil | `registered_as` (personal → "Personal", company → "Perusahaan"), `ktp.*` (`gender` → Laki-laki/Perempuan, `dob` → "15 Maret 1995"); foto dari `ktp.photo_url`, placeholder KTP bila `null` |
| Informasi Alamat | `address.*` |
| Informasi Data Bank | `bank.bank_name`, `bank.bank_account`, `bank.bank_account_name` |

- Akun belum verifikasi: `ktp`, `address`, `bank` bernilai `null` → bagian
  itu menampilkan "Belum ada data. Lengkapi verifikasi akun terlebih dahulu."
  dan tombol Ubah-nya nonaktif.
- Error → tampilan error dengan tombol coba lagi.

## Skenario mock

User dibaca dari access token mock (`mock-access-<user_id>-…`); status
disimpan bersama di `MockAccountState` (memori).

| Login | Hasil `GET /profile` |
|---|---|
| `081222222222` / `Rahasia123` | `verified`, profil lengkap (John Doe) |
| `081234567890` / `Rahasia123` | `unverified`, hanya data akun; KTP/alamat/bank `null` |
| `081244444444` / `Rahasia123` | `rejected` + `kyc_rejection_reason`; tombol Verifikasi Ulang → submit → `pending` |
| `081266666666` / `Rahasia123` | `pending` tetap (tidak otomatis disetujui), KTP/alamat/bank terisi; kartu "Verifikasi Sedang Diproses", menu lelang → popup sedang diproses |
| `081255555555` / `Rahasia123` | `verified` + `account_status` `suspended` → menu lelang menampilkan popup akun dibekukan |
| `081234567890` setelah submit KYC | `pending`, KTP/alamat/bank dari data submit |
| … 1 menit setelah submit | otomatis `verified` (meniru admin menyetujui) |
| Tanpa token | 401 |
