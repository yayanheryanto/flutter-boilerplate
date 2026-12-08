# API Notifikasi — Kontrak & Mock

Path: `lib/features/inbox/data/datasources/inbox_endpoints.dart` · Mock:
`lib/features/inbox/data/mock/inbox_mock_api.dart`.

Respons sukses memakai amplop `{ "reff_no", "response" }` (lihat
[`auth.md`](auth.md)). Semua endpoint butuh header `Authorization`.

## Alur

```
Dashboard ── ikon lonceng ──▶ /notifications ──GET /notifications?page=1&per_page=10──▶ daftar
     │  scroll ke bawah ──GET /notifications?page=2&per_page=10──▶ ditambahkan (selama has_more)
     │  dikelompokkan: Hari ini · Kemarin · Sebelumnya
     │  tap item ──▶ POST /notifications/{id}/read ──▶ /notifications/:id
     │      GET /notifications/{id} → judul, waktu, pesan, info tambahan
     │      auction_schedule → tombol "Lihat Lelang"
     │      auction_won      → tombol "Lakukan Pelunasan"
     └── "Tandai dibaca" (app bar) ──▶ POST /notifications/read-all
```

- Belum dibaca: latar kuning muda, judul tebal, titik merah.
- Badge angka di ikon lonceng dashboard = `unread_count` dari
  `GET /notifications?page=1&per_page=1`. Dimuat saat dashboard tampil, saat kembali dari halaman
  Notifikasi, saat aplikasi kembali dari background, dan saat push baru
  diterima (pakai `unread_count` dari push bila ada); ikut berkurang saat item
  ditandai dibaca.
- Tandai dibaca bersifat optimis (UI langsung berubah).
- 10 per halaman, infinite scroll: halaman berikutnya dimuat saat scroll
  mendekati bawah (skeleton di bawah daftar), gagal → "Coba lagi".
- Pull-to-refresh memuat ulang dari halaman 1; kosong → "Belum ada notifikasi".
- "Tandai dibaca" menandai semua di server, termasuk halaman yang belum dimuat.

## Jenis notifikasi (`type`)

| `type` | Kapan | Ikon |
|---|---|---|
| `auction_schedule` | Jadwal / waktu lelang terbaru | Kalender (biru) |
| `auction_won` | User menang lelang yang diikuti | Piala (kuning) |
| `auction_lost` | User tidak menang lelang yang diikuti | Palu lelang (abu) |
| `deposit_refund` | Deposit lelang dikembalikan (mis. setelah tidak menang) | Dompet (hijau) |

`type` lain ditampilkan dengan ikon lonceng umum.

## `GET /notifications`

| Query | Keterangan |
|---|---|
| `page` | Halaman, mulai `1` (default `1`) |
| `per_page` | Item per halaman (default `10`, maks. `50`) |

Respons `200` — urut terbaru dulu:

```json
{
  "reff_no": "79465b44-3f8e-4b9c-b43b-1626cea61ee6",
  "response": {
    "items": [
      {
        "id": "notif-2",
        "type": "auction_won",
        "title": "Selamat! Anda memenangkan lelang",
        "message": "Anda menjadi pemenang lelang HONDA BEAT 2022 dengan harga Rp12.500.000. Segera lakukan pelunasan sebelum 5 Des 2026 pukul 23.59 WIB.",
        "created_at": "2026-12-02T10:30:00.000",
        "is_read": false,
        "data": {
          "auction_id": "auc-88",
          "auction_name": "HONDA BEAT 2022",
          "amount": "12500000",
          "payment_due_at": "2026-12-05T23:59:00.000"
        }
      }
    ],
    "unread_count": 3,
    "pagination": { "page": 1, "per_page": 10, "total": 25, "has_more": true }
  }
}
```

| Field | Keterangan |
|---|---|
| `title` / `message` | Teks yang ditampilkan (message maks. 3 baris di daftar, penuh di detail) |
| `created_at` | ISO 8601 → "10.30", "Kemarin, 10.30", atau "28 Nov 2026, 10.30" |
| `is_read` | Status dibaca |
| `data` | Opsional, data tambahan per jenis (string). Contoh: `auction_id`, `auction_name`, `starts_at`, `amount`, `payment_due_at`, `bank_name`, `bank_account` |
| `unread_count` | Jumlah **semua** notifikasi belum dibaca (bukan hanya di halaman ini) |
| `pagination` | Lihat [README.md](README.md) → Pagination |

## `GET /notifications/{id}`

Satu notifikasi (bentuk sama dengan item di daftar). Dipakai halaman detail,
sehingga bisa dibuka langsung dari push notification / deep link
`/notifications/notif-2`. Bila belum dibaca, aplikasi lalu memanggil
`POST /notifications/{id}/read`.

Info tambahan di halaman detail diambil dari `data` (yang terisi saja):

| Label | Key `data` |
|---|---|
| Lelang | `auction_name` |
| Waktu Mulai | `starts_at` (ISO 8601) |
| Harga Akhir / Nominal Deposit | `amount` (angka, rupiah) |
| Batas Pelunasan | `payment_due_at` (ISO 8601) |
| Rekening Tujuan | `bank_name` + `bank_account` |

| Status | `code` | Kapan |
|---|---|---|
| 404 | `NOTIFICATION_NOT_FOUND` | Notifikasi tidak ditemukan |

## `POST /notifications/{id}/read`

Tanpa body. Respons `200`:

```json
{ "reff_no": "…", "response": { "message": "Notifikasi ditandai dibaca" } }
```

| Status | `code` | Kapan |
|---|---|---|
| 404 | `NOTIFICATION_NOT_FOUND` | Notifikasi tidak ditemukan |

## `POST /notifications/read-all`

Tanpa body. Respons `200`:

```json
{ "reff_no": "…", "response": { "message": "Semua notifikasi ditandai dibaca" } }
```

## Push notification (FCM)

Daftar notifikasi & status dibaca **selalu dari server**. Push hanya "bel"
(memberi tahu ada notifikasi baru) dan jalan pintas ke detailnya.

```
Backend: event (mis. menang lelang)
  1. simpan ke tabel notifications → dapat id
  2. kirim FCM ke semua token milik user
App:
  foreground  → local notification + badge diperbarui (+ daftar dimuat ulang
                bila halaman Notifikasi sedang terbuka)
  background  → tray sistem; badge dimuat ulang saat aplikasi dibuka lagi
  tap         → /notifications/{notification_id} → GET detail (otomatis
                ditandai dibaca) → badge diperbarui
  terminated  → setelah login/dashboard tampil, langsung ke detail
```

### Payload FCM

```json
{
  "notification": { "title": "Selamat! Anda memenangkan lelang", "body": "HONDA BEAT 2022 …" },
  "data": { "notification_id": "notif-2", "type": "auction_won", "unread_count": "3" }
}
```

| `data` | Wajib | Keterangan |
|---|---|---|
| `notification_id` | Ya | `id` notifikasi inbox → halaman detail |
| `type` | Ya | Jenis notifikasi (channel Android `Lelang` untuk semua jenis lelang/deposit) |
| `unread_count` | Tidak | Jumlah belum dibaca terbaru (string); ada → badge diperbarui tanpa request |

Rute halaman ditentukan aplikasi, backend tidak mengirim `route`.

### `POST /devices`

Dipanggil setiap dashboard tampil (setelah login / buka aplikasi dengan sesi)
dan saat Firebase memperbarui token (hanya bila login). Dikirim ulang walau
token sama karena logout menghapus token di server.
Satu user bisa punya banyak perangkat; backend mengirim push ke semua token.

```json
{ "device_id": "8f14e45f-ceea-467f-a0e6-3f1c2f5a8b21", "fcm_token": "dXk3…", "platform": "android" }
```

| Field | Keterangan |
|---|---|
| `device_id` | ID instalasi aplikasi (sama dengan `device_id` saat login) |
| `fcm_token` | Token FCM |
| `platform` | `android` \| `ios` |

Respons `200`. Field kosong / platform lain → `422`. Mendaftar ulang dengan
`device_id` yang sama **mengganti** token lama (upsert).

### Logout

Tidak ada endpoint hapus token terpisah: `POST /auth/logout` mengirim
`device_id`, lalu server mencabut sesi **dan** menghapus token push perangkat
itu dalam satu proses (lihat `auth.md`).

Backend juga sebaiknya:
- menghapus token perangkat saat sesi dicabut paksa (refresh token
  kedaluwarsa, akun dibekukan, logout dari semua perangkat);
- menghapus token yang ditolak FCM (`UNREGISTERED`).

## Data mock

Waktu relatif terhadap saat aplikasi dibuka; status dibaca disimpan di memori.

| id | `type` | Judul | Waktu | Dibaca |
|---|---|---|---|---|
| `notif-1` | `auction_schedule` | Jadwal lelang baru | 25 menit lalu | Belum |
| `notif-2` | `auction_won` | Selamat! Anda memenangkan lelang | 3 jam lalu | Belum |
| `notif-3` | `auction_lost` | Lelang telah berakhir | Kemarin | Belum |
| `notif-4` | `deposit_refund` | Deposit dikembalikan | Kemarin | Sudah |
| `notif-5` | `auction_schedule` | Lelang dimulai 1 jam lagi | 4 hari lalu | Sudah |
| `notif-6` … `notif-25` | bergantian `auction_schedule` / `auction_lost` / `deposit_refund` | — | 5–43 hari lalu | Sudah (kecuali `notif-9` & `notif-15`) |

Total 25 → `per_page=10`: halaman 1–2 berisi 10, halaman 3 berisi 5. `unread_count` awal = 5.
