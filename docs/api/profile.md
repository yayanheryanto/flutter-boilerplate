# API Profil

Endpoint di `lib/features/profile/data/datasources/profile_endpoints.dart`,
mock di `lib/features/profile/data/mock/profile_mock_api.dart`. Format respons
mengikuti envelope `{ "reff_no", "response" }` seperti di [auth.md](auth.md).

## `GET /profile`

Dipanggil saat halaman **Pengaturan Profil** dibuka (bisa tarik untuk
memuat ulang). Nama & format field KTP/alamat sama dengan OCR KTP dan submit
verifikasi ([kyc.md](kyc.md)).

```json
{
  "reff_no": "…",
  "response": {
    "user_id": "usr_verified",
    "name": "John Doe",
    "email": "test@gmail.com",
    "phone": "081222222222",
    "is_account_verified": true,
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

User dibaca dari access token mock (`mock-access-<user_id>-…`).

| Login | Hasil `GET /profile` |
|---|---|
| `081222222222` / `Rahasia123` | Profil lengkap (John Doe) |
| `081234567890` / `Rahasia123` | Hanya data akun; KTP/alamat/bank `null` |
| Tanpa token | 401 |
