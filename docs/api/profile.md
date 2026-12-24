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
bila `user_id`-nya sama dengan user yang login. Nama & format field
sama dengan submit verifikasi ([kyc.md](kyc.md)).

```json
{
  "reff_no": "…",
  "response": {
    "user_id": "usr_188a…",
    "name": "JOHN DOE",
    "phone": "081222222222",
    "email": "test@gmail.com",
    "status": "active",
    "photo_url": null,
    "created_at": "2026-12-24T02:44:40.510",
    "profile_id": "01a2a5ef-…",
    "full_name": "JOHN DOE",
    "birth_place": "SURABAYA",
    "birth_date": "1990-01-01",
    "gender": "L",
    "occupation": "KARYAWAN SWASTA",
    "citizenship": "WNI",
    "full_address": "JL. CONTOH NO. 1",
    "rt": "001",
    "rw": "002",
    "province_id": "32",
    "city_id": "3273",
    "district_id": "327301",
    "subdistrict_id": "3273011002",
    "bank_id": "009",
    "bank_account_holder_name": "JOHN DOE",
    "ktp_image_path": "/2026/12/…/FOTO_KTP_….png",
    "is_complete": true,
    "next_step": "complete"
  }
}
```

Belum verifikasi: `status` `pending_verification`; `profile_id`, data KTP, alamat,
dan bank bernilai `null`.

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
| Informasi Profil | `full_name`, `birth_place`, `birth_date` (→ "15 Maret 1995"), `gender` (L/P → Laki-laki/Perempuan), `occupation`, `citizenship`; `nik` belum dikirim backend → "-" |
| Foto KTP | `AppConfig.fileBaseUrl` (per environment, dev: `https://api.example.com/tmp`) + `ktp_image_path`; kosong / gagal dimuat → placeholder |
| Informasi Alamat | `full_address`, `rt`, `rw`; nama wilayah dicari dari `*_id` di daftar wilayah (`/profile/provinces` dst.) |
| Informasi Data Bank | nama bank dicari dari `bank_id` di daftar bank; `bank_account_holder_name`; `bank_account_number` belum dikirim backend → "-" |

- Akun belum verifikasi: data profil, alamat, dan bank kosong → bagian
  itu menampilkan "Belum ada data. Lengkapi verifikasi akun terlebih dahulu."
  dan tombol Ubah-nya nonaktif.
- Error → tampilan error dengan tombol coba lagi.

### Ubah data

Ubah Profil, Ubah Alamat, dan Ubah Data Bank disimpan ke endpoint yang sama
dengan verifikasi, `POST /profile/verify-data` ([kyc.md](kyc.md)). **Hanya field
yang berubah** yang dikirim, mis. mengganti pekerjaan:

```json
{ "occupation": "WIRASWASTA" }
```

- NIK & foto KTP tidak bisa diubah, jadi tidak pernah dikirim.
- Tidak ada yang berubah → tidak ada request, tampil toast "Tidak ada data yang
  diubah."
- Berhasil → toast, kembali ke Pengaturan Profil, data dimuat ulang.
