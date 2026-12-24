# API Auth — Kontrak & Mock

Kontrak ini dipakai bersama oleh aplikasi (`AuthRemoteDataSource`) dan mock
(`lib/features/auth/data/mock/auth_mock_api.dart`). Path ada di
`lib/features/auth/data/datasources/auth_endpoints.dart`; base URL di
`lib/core/config/app_config.dart`.

Semua body & respons memakai JSON `snake_case`.

## Backend asli (Mega Lelang API, FastAPI)

Endpoint berikut **sudah ke backend asli**, walau `AppConfig.useMock` aktif
(route mock-nya dihapus, jadi `MockInterceptor` meneruskannya ke jaringan):
`/auth/register`, `/auth/otp/generate`, `/auth/otp/verify`, `/auth/login`,
`/auth/refresh`, `/auth/logout`, `/auth/me`, `/profile/verify-data`,
`/articles`, `/auth/ocr-ktp`, `/profile/provinces`, `/profile/cities`,
`/profile/districts`, `/profile/subdistricts`, `/master/banks`. Lupa password masih mock.

| | Dev | Staging / Prod |
|---|---|---|
| Base URL | `http://192.168.17.220:8000/api/v1` | TODO di `AppConfig` |
| Header `apikey` | konstanta di `AppConfig` (flavor dev) | TODO (secret CI) |

- Header `apikey` dikirim di semua request (`DioClient`), termasuk refresh
  token. Endpoint terproteksi juga memakai `Authorization: Bearer …`.
- HTTP (bukan HTTPS) ke IP lokal diizinkan hanya di flavor dev Android
  (`android/app/src/dev/res/xml/network_security_config.xml`) dan untuk
  jaringan lokal di iOS (`NSAllowsLocalNetworking`).
- Error backend `{"reff_no": ..., "error": {"code": ..., "message": ...}}`
  dan error FastAPI `{"detail": "..."}` / `{"detail": [{"loc": [...], "msg": "..."}]}`
  juga dibaca `ErrorMapper` (lihat di bawah).
- `GET /health` (root host, bukan `/api/v1`) dicek sekali saat aplikasi
  dibuka (`HealthService`, timeout 5 detik, aktif bila
  `AppConfig.checkServerHealth`; sekarang hanya dev). Selain HTTP 2xx →
  halaman "Yah, Ada Gangguan Sebentar" dengan tombol "Coba Lagi".
- `GET /auth/me` dipakai sebagai sumber profil (`ProfileEndpoints.profile`).
  `POST /profile/verify-data` dipakai untuk submit verifikasi akun. Mock profil/NPL/lelang membaca `user_id` dari klaim
  `sub`/`user_id` JWT backend asli.

**Respons sukses (200)** dibungkus amplop berisi `reff_no` (ID pelacakan,
UUID) dan `response` (data):

```json
{
  "reff_no": "79465b44-3f8e-4b9c-b43b-1626cea61ee6",
  "response": { "user_id": "usr_1717000000000", "name": "Testing", "email": "test@gmail.com" }
}
```

`ApiEnvelopeInterceptor` membuka amplop ini di satu tempat, jadi model &
datasource hanya memetakan isi `response`. `reff_no` disimpan di
`Response.extra['reff_no']` dan dicatat di log.

**Respons error** memakai bentuk standar yang dibaca `ErrorMapper`, plus `reff_no`
(format FastAPI `detail` dinormalisasi ke bentuk ini: `detail` string →
`message`; `detail` objek → digabung; `detail` list validasi → `errors` per
field dari elemen terakhir `loc`):

```json
{
  "reff_no": "79465b44-3f8e-4b9c-b43b-1626cea61ee6",
  "message": "Data pendaftaran tidak valid",
  "errors": { "email": ["Email sudah terdaftar"] }
}
```

`code` opsional: kode error yang bisa dibaca mesin (mis. `OTP_EXPIRED`,
`OTP_INVALID`, `ACCOUNT_NOT_VERIFIED`, `ACCOUNT_SUSPENDED`, `INVALID_CREDENTIALS`, `PHONE_NOT_REGISTERED`, `OTP_DELIVERY_FAILED`, `RESET_TOKEN_EXPIRED`) untuk membedakan
sebab dengan status HTTP yang sama — aplikasi bercabang berdasarkan `code`
(`AppFailure.code`, konstanta di `lib/features/auth/domain/auth_error_codes.dart`),
bukan angka status atau teks `message`.

### Penanganan di aplikasi (`lib/core/errors/error_mapper.dart`)

| Status | `AppFailure` | Pesan yang tampil |
|---|---|---|
| 400 tanpa `errors` | `ServerFailure` | `message`, atau "Permintaan tidak valid." |
| 400 / 422 dengan `errors` | `ValidationFailure` | `message` + pesan per field di bawah input |
| 401 | `UnauthorizedFailure` | `message`, atau "Sesi Anda telah berakhir…" |
| 403 | `ForbiddenFailure` | `message`, atau "Anda tidak memiliki akses…" |
| 404 | `NotFoundFailure` | `message`, atau "Data tidak ditemukan." |
| 409 | `ConflictFailure` | `message`, atau "Data sudah ada…" |
| 429 | `TooManyRequestsFailure` | `message`, atau "Terlalu banyak permintaan…" |
| 5xx | `ServerFailure` | "Terjadi gangguan pada server…" — `message` server hanya dipakai bila body juga membawa `code` |
| Timeout / tanpa koneksi | `TimeoutFailure` / `NetworkFailure` | Pesan bawaan bahasa Indonesia |

`errors` opsional dan hanya untuk `422`. Key-nya = nama field request; pesan
pertama tampil langsung di bawah field terkait pada form.

---

## Alur login

```
LoginPage dibuka ── sesi tersimpan & belum kedaluwarsa? ──▶ /dashboard (auto-login)
     │
     ▼
POST /auth/login ──200──▶ token disimpan ──▶ /dashboard
     ├──────────403──▶ nomor belum diverifikasi ──▶ OtpPage (request OTP register)
     └──401/403/404/422/429──▶ pesan error (field / popup)
```

### `POST /auth/login`

Request

```json
{
  "phone": "081234567890",
  "password": "Rahasia123",
  "device_id": "3f2b8c1e-9a4d-4f6b-8e21-7c5d0a9b1e44"
}
```

`phone` dinormalisasi aplikasi ke format `08…`.

`device_id` (hanya di login) = **ID instalasi** aplikasi: UUID v4 yang dibuat
sekali saat pertama dibutuhkan lalu disimpan di Hive (`settings_box`). Tetap
sama setelah logout, dan berubah bila aplikasi di-uninstall. Lihat `lib/core/services/device_id_service.dart`.

Respons `200` — sesi login (sama dengan respons `/auth/otp/verify`):

```json
{
  "reff_no": "79465b44-3f8e-4b9c-b43b-1626cea61ee6",
  "response": {
    "user_id": "usr_demo",
    "email": "demo@emas.id",
    "display_name": "Pengguna Demo",
    "photo_url": null,
    "access_token": "…",
    "refresh_token": "…",
    "token_expiry": "2026-11-27T14:00:00.000"
  }
}
```

Status verifikasi akun **tidak** ada di respons login — diambil dari
`status` di [`GET /auth/me`](profile.md) agar selalu terbaru (mis. setelah
submit verifikasi tanpa login ulang). Respons OTP verify (register) memakai
format sesi yang sama.

| Status | `code` | Kapan | Tampil di aplikasi |
|---|---|---|---|
| 401 | `INVALID_CREDENTIALS` | Nomor terdaftar, password salah | Popup: *Nomor ponsel atau Kata sandi yang dimasukkan salah* |
| 404 | `PHONE_NOT_REGISTERED` | Nomor HP belum terdaftar | Popup: *Nomor ponsel yang dimasukan belum terdaftar* |
| 403 | `ACCOUNT_SUSPENDED` | Akun dibekukan (dicek setelah password benar) | Popup: *Akun anda dibekukan, silahkan hubungi kantor Mega Finance terdekat* |
| 403 | `ACCOUNT_NOT_VERIFIED` | Nomor belum diverifikasi | Halaman OTP terbuka |
| 422 | — | Format input tidak valid (`errors.phone` / `errors.password` / `errors.device_id`) | Pesan di bawah field |
| 429 | — | Password salah 3x (terkunci sementara) | Popup dengan `message` server |
| 500 | — | Server error | Popup |

Semua popup error memakai judul **Kesalahan** dan ikon alert (`AppErrorDialog`).
Teks popup = `message` dari backend apa adanya (aplikasi tidak menimpa teks
berdasarkan `code`; `code` hanya dipakai untuk perilaku, mis. membuka halaman
OTP). Backend diharapkan mengirim `message` berikut:

| `code` | `message` yang diharapkan |
|---|---|
| `INVALID_CREDENTIALS` | Nomor ponsel atau Kata sandi yang dimasukkan salah |
| `PHONE_NOT_REGISTERED` (login) | Nomor ponsel yang dimasukan belum terdaftar |
| `PHONE_NOT_REGISTERED` (lupa password) | Nomor ponsel tidak terdaftar! |
| `ACCOUNT_SUSPENDED` | Akun anda dibekukan, silahkan hubungi kantor Mega Finance terdekat |
| `OTP_INVALID` | Kode OTP anda belum sesuai. Silahkan kirim ulang kode OTP |
| `OTP_EXPIRED` | Kode OTP anda sudah kadaluarsa. Silahkan kirim ulang kode OTP |

---

## Alur register

```
RegisterPage ──POST /auth/register──────▶ akun dibuat (pending_verification)
     │                                     (respons: data user)
     ▼
OtpPage dibuka ──POST /auth/otp/generate──▶ OTP terkirim (verificationId = nomor HP)
     ├────────────POST /auth/otp/verify────▶ akun aktif ──▶ toast ──▶ /login
     └────────────POST /auth/otp/generate──▶ OTP baru + cooldown 60 detik
```

Verifikasi OTP **tidak** memberi token: user kembali ke halaman login dengan
toast "Nomor berhasil diverifikasi. Silakan masuk.".

Request OTP dilakukan `OtpBloc` saat halaman OTP terbuka, terpisah dari
register. Bila gagal (mis. SMS gateway down), user cukup menekan "Kirim ulang"
— tidak perlu mendaftar ulang.

### `POST /auth/register`

Request — seluruh isi form:

```json
{
  "name": "Dinar Daniswara",
  "phone": "081234567889",
  "email": "dinar@gmail.com",
  "password": "Rahasia123!",
  "password_confirmation": "Rahasia123!",
  "terms_accepted": true
}
```

`phone` sudah dinormalisasi aplikasi ke format `08…` (tanpa spasi/strip,
`+62`/`62` → `0`). `email` di-lowercase.

Aturan `password`: minimal 8 karakter, berisi huruf kecil, huruf besar, angka,
dan karakter khusus (selain huruf/angka/spasi). Pesan error:
*Minimal 8 karakter terdiri dari huruf kecil dan besar, angka, serta karakter khusus*.
Backend wajib memvalidasi ulang aturan yang sama.

Respons `200`

```json
{
  "reff_no": "79465b44-3f8e-4b9c-b43b-1626cea61ee6",
  "response": {
    "user_id": "usr_1717000000000",
    "name": "Dinar Daniswara",
    "phone": "081234567889",
    "email": "dinar@gmail.com",
    "status": "pending_verification",
    "created_at": "2026-11-26T14:00:00.000"
  }
}
```

| Status | Kapan |
|---|---|
| 422 | Validasi gagal / email atau HP sudah terdaftar / password tidak memenuhi aturan / konfirmasi password beda / S&K belum disetujui (`errors` per field) |
| 500 | Server error |

### `POST /auth/otp/generate`

Request

```json
{ "phone": "081234567889" }
```

Khusus OTP register; juga dipakai untuk kirim ulang (cooldown 60 detik,
maksimal 3x per jam). Lupa password memakai endpoint sendiri, lihat
[Alur lupa password](#alur-lupa-password).

Respons `200`

```json
{
  "reff_no": "79465b44-3f8e-4b9c-b43b-1626cea61ee6",
  "response": {
    "purpose": "REGISTER",
    "expires_at": "2026-12-21T10:40:00+07:00",
    "debug_otp": "123456"
  }
}
```

`debug_otp` hanya ada di development. Aplikasi (`OtpGenerateResponseModel`)
memakai nomor HP sebagai `verificationId`, menyamarkan nomor untuk teks
tujuan, menghitung masa berlaku dari `expires_at`, dan memakai cooldown 60
detik.

### `POST /auth/otp/verify`

Request

```json
{ "phone": "081234567889", "code": "123456" }
```

Respons `200` — akun aktif, tanpa token:

```json
{
  "reff_no": "79465b44-3f8e-4b9c-b43b-1626cea61ee6",
  "response": { "status": "active", "user_id": "usr_1717000000000" }
}
```

---

### `POST /auth/refresh`

```json
{ "refresh_token": "…", "device_id": "8f14e45f-ceea-467f-a0e6-3f1c2f5a8b21" }
```

Dipanggil otomatis `AuthInterceptor` saat respons 401; token lama dirotasi.

### `POST /auth/logout`

Token dikirim lewat header `Authorization: Bearer …`. Backend asli tidak
membutuhkan body (body `device_id` di bawah diabaikan).

```json
{ "device_id": "8f14e45f-ceea-467f-a0e6-3f1c2f5a8b21" }
```

| Field | Keterangan |
|---|---|
| `device_id` | ID instalasi aplikasi (sama dengan saat login). Server mencabut sesi **dan** menghapus token push perangkat ini (`POST /devices`), agar akun yang keluar tidak menerima notifikasi di perangkat ini |

Respons `200`

```json
{
  "reff_no": "79465b44-3f8e-4b9c-b43b-1626cea61ee6",
  "response": {
    "message": "Berhasil keluar"
  }
}
```

Sesi lokal (token & data user di Hive) **selalu** dihapus aplikasi, apa pun
respons server — gagal logout di server (mis. offline) tidak menahan user tetap
login.

---

## Alur lupa password

```
Login ──"Lupa Password?"──▶ ForgotPasswordPage (nomor HP)
     │
     ▼
POST /auth/password/forgot ──200──▶ OtpPage (purpose forgotPassword, verification_id)
     └──404/422/5xx──▶ popup error
     │
     ▼
POST /auth/password/verify-otp ──200──▶ reset_token ──▶ ChangePasswordPage
     ├──422 OTP_INVALID / OTP_EXPIRED──▶ popup, input OTP dikosongkan
     └──"Kirim ulang"──▶ POST /auth/otp/resend (mock, verification_id sama, maks 3x)
     │
     ▼
POST /auth/password/reset ──200──▶ snackbar sukses ──▶ /login (password baru)
     ├──422 errors.password──▶ popup error
     └──422 RESET_TOKEN_EXPIRED──▶ kembali ke ForgotPasswordPage
```

- OTP di-request oleh halaman Lupa Password, jadi `OtpBloc` tidak me-request
  lagi (beda dengan register).
- `reset_token` sekali pakai dan berlaku 10 menit.
- Halaman OTP diganti (`pushReplacement`) oleh halaman password baru, sehingga
  tombol back tidak membuka OTP yang sudah terpakai.
- Lupa password tidak membuat sesi login; user masuk lagi lewat halaman login.

### Di aplikasi

| Lapisan | File |
|---|---|
| Endpoint | `data/datasources/auth_endpoints.dart` — `forgotPassword`, `verifyResetOtp`, `resetPassword` |
| Model | `data/models/password_reset_models.dart` — `ForgotPasswordRequestModel`, `ResetTokenModel`, `ResetPasswordRequestModel` (respons OTP memakai `OtpChallengeModel`) |
| Use case | `domain/usecases/auth/forgot_password_usecase.dart` — `ForgotPasswordUseCase`, `VerifyResetOtpUseCase`, `ResetPasswordUseCase` |
| State | `ForgotPasswordCubit` (kirim OTP), `OtpBloc` (verifikasi & kirim ulang), `ResetPasswordCubit` (simpan password) |
| Halaman | `forgot_password_page.dart` → `otp_page.dart` → `change_password_page.dart` (menerima `resetToken` lewat `extra`) |
| Mock | `data/mock/auth_mock_api.dart` — `_forgotPassword`, `_verifyResetOtp`, `_resetPassword` |

Semua path relatif terhadap `lib/features/auth/`. Ganti password dari menu
profil (`ChangePasswordPage` tanpa `resetToken`) belum tersambung ke API.

### `POST /auth/password/forgot`

Request

```json
{ "phone": "081234567890" }
```

Respons `200` — (mock):

```json
{
  "reff_no": "79465b44-3f8e-4b9c-b43b-1626cea61ee6",
  "response": {
    "verification_id": "rst_otp_1717000000000",
    "destination": "08******7890",
    "expires_in": 300,
    "resend_in": 60
  }
}
```

| Status | Kapan |
|---|---|
| 422 | Format nomor HP tidak valid (`errors.phone`) |
| 404 | Nomor HP belum terdaftar (`"code": "PHONE_NOT_REGISTERED"`) → popup *Nomor ponsel tidak terdaftar!* |
| 503 | SMS gagal dikirim (`"code": "OTP_DELIVERY_FAILED"`) |

### `POST /auth/password/verify-otp`

Request

```json
{ "verification_id": "rst_otp_1717000000000", "otp_code": "123456" }
```

Respons `200`

```json
{
  "reff_no": "79465b44-3f8e-4b9c-b43b-1626cea61ee6",
  "response": { "reset_token": "rst_1717000000000", "expires_in": 600 }
}
```

| Status | Kapan |
|---|---|
| 422 | Kode salah (`OTP_INVALID`) / kedaluwarsa (`OTP_EXPIRED`), `errors.otp_code` |
| 404 | `verification_id` tidak dikenal atau bukan sesi lupa password |

### `POST /auth/password/reset`

Request

```json
{
  "reset_token": "rst_1717000000000",
  "password": "RahasiaBaru123!",
  "password_confirmation": "RahasiaBaru123!"
}
```

`password` wajib memenuhi aturan password (sama dengan register).

Respons `200`

```json
{
  "reff_no": "79465b44-3f8e-4b9c-b43b-1626cea61ee6",
  "response": { "message": "Password berhasil diubah" }
}
```

| Status | Kapan |
|---|---|
| 422 | Validasi gagal (`errors.password`, `errors.password_confirmation`), termasuk password baru sama dengan yang lama |
| 422 | Token tidak valid / kedaluwarsa / sudah dipakai (`"code": "RESET_TOKEN_EXPIRED"`) → aplikasi kembali ke halaman Lupa Password |

---

## Skenario mock (lupa password)

| Input | Hasil |
|---|---|
| Lupa password `081234567890` → OTP `123456` → password baru | Berhasil → login dengan password baru (di backend asli belum berlaku) |
| Lupa password nomor belum terdaftar | 404 — popup "Nomor ponsel tidak terdaftar!" |
| Lupa password `081288888888` | 503 — SMS gagal |
| Lupa password `081299999999` | 500 — server error |
| OTP `000000` | 422 `OTP_EXPIRED` — popup kadaluarsa |
| OTP lain selain `123456` | 422 `OTP_INVALID` — popup belum sesuai |
| Kirim ulang ke-4 | 429 — batas tercapai |
| Password baru = `Rahasia123` (akun demo) | 422 — sama dengan password lama |

Latensi mock default 800 ms (`MockRegistry.defaultDelay`).

## Pindah ke backend asli

1. Sesuaikan path di `AuthEndpoints` (dan base URL di `AppConfig`) bila berbeda.
2. Bila bentuk JSON berbeda, ubah `fromJson`/`toJson` di `data/models/`.
3. Hapus `...AuthMockApi().routes` dari `lib/app/di/mock_module.dart`
   **atau** jalankan dengan `--dart-define=USE_MOCK=false` untuk mematikan
   semua mock sekaligus.
4. `flutter pub run build_runner build --delete-conflicting-outputs`.

Endpoint lain tetap boleh memakai mock selama route-nya masih terdaftar:
`MockInterceptor` hanya menjawab request yang punya handler, sisanya diteruskan
ke jaringan.
