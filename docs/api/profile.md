# API Profil

Endpoint di `lib/features/profile/data/datasources/profile_endpoints.dart`
(backend asli, tanpa mock). Format respons
mengikuti envelope `{ "reff_no", "response" }` seperti di [auth.md](auth.md).

## `GET /auth/me` (dulu `GET /profile`)

Sumber data akun **dan status verifikasi akun** (`status`). Dipanggil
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
    "status": "active",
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
      "city": "KOTA JAKARTA SELATAN",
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

Respons 200 (belum verifikasi): `status` `pending_verification`, `registered_as`,
`ktp`, `address`, `bank` bernilai `null`.

### `status`

| Nilai | Arti | Kartu verifikasi di dashboard | Menu lelang |
|---|---|---|---|
| `active` | Sudah terverifikasi | Disembunyikan | Terbuka |
| `pending_verification` | Belum terverifikasi | "Verifikasi Akun Sekarang!" + tombol Verifikasi | Popup minta verifikasi |
| `suspended` | Dibekukan setelah login | Disembunyikan | Popup akun dibekukan |

Nilai lain / tidak ada → dianggap `pending_verification`. Selama status pertama kali
dimuat (belum ada cache) kartu tampil sebagai skeleton.

Setelah `POST /profile/verify-data` berhasil, aplikasi langsung menyimpan
`active` ke cache sehingga kartu verifikasi hilang dan menu lelang terbuka
tanpa menunggu `GET /auth/me`; pemuatan berikutnya mengikuti backend.

### Akses menu lelang di dashboard (Mobil / Motor / Elektronik)

Dicek berurutan berdasarkan status terakhir dari `GET /auth/me`:

| Kondisi | Popup |
|---|---|
| `status` = `suspended` | Kesalahan: "Akun anda dibekukan, silahkan hubungi kantor Mega Finance terdekat" (sama seperti login) |
| `status` = `pending_verification` | "Anda tidak bisa menggunakan fitur ini, silahkan melakukan verifikasi terlebih dahulu" — tombol **Tutup** & **Verifikasi** (→ panduan foto KTP) |
| Status belum termuat | Muat ulang status + popup "coba lagi" |
| `status` = `active` | Lanjut (Mobil/Motor → daftar lelang, Elektronik → halaman fitur belum tersedia) |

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
