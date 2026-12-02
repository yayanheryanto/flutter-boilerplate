# API Notifikasi — Kontrak & Mock

Path: `lib/features/inbox/data/datasources/inbox_endpoints.dart` · Mock:
`lib/features/inbox/data/mock/inbox_mock_api.dart`.

Respons sukses memakai amplop `{ "reff_no", "response" }` (lihat
[`auth.md`](auth.md)). Semua endpoint butuh header `Authorization`.

## Alur

```
Dashboard ── ikon lonceng ──▶ /notifications ──GET /notifications──▶ daftar
     │  dikelompokkan: Hari ini · Kemarin · Sebelumnya
     │  tap item ──▶ POST /notifications/{id}/read ──▶ /notifications/:id
     │      GET /notifications/{id} → judul, waktu, pesan, info tambahan
     │      auction_schedule → tombol "Lihat Lelang"
     │      auction_won      → tombol "Lakukan Pelunasan"
     └── "Tandai dibaca" (app bar) ──▶ POST /notifications/read-all
```

- Belum dibaca: latar kuning muda, judul tebal, titik merah.
- Badge angka di ikon lonceng dashboard = `unread_count` dari
  `GET /notifications`. Dimuat saat dashboard tampil, saat kembali dari halaman
  Notifikasi, dan saat push notification baru diterima; ikut berkurang saat
  item ditandai dibaca.
- Tandai dibaca bersifat optimis (UI langsung berubah).
- Pull-to-refresh memuat ulang; kosong → "Belum ada notifikasi".

## Jenis notifikasi (`type`)

| `type` | Kapan | Ikon |
|---|---|---|
| `auction_schedule` | Jadwal / waktu lelang terbaru | Kalender (biru) |
| `auction_won` | User menang lelang yang diikuti | Piala (kuning) |
| `auction_lost` | User tidak menang lelang yang diikuti | Palu lelang (abu) |
| `deposit_refund` | Deposit lelang dikembalikan (mis. setelah tidak menang) | Dompet (hijau) |

`type` lain ditampilkan dengan ikon lonceng umum.

## `GET /notifications`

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
    "unread_count": 3
  }
}
```

| Field | Keterangan |
|---|---|
| `title` / `message` | Teks yang ditampilkan (message maks. 3 baris di daftar, penuh di detail) |
| `created_at` | ISO 8601 → "10.30", "Kemarin, 10.30", atau "28 Nov 2026, 10.30" |
| `is_read` | Status dibaca |
| `data` | Opsional, data tambahan per jenis (string). Contoh: `auction_id`, `auction_name`, `starts_at`, `amount`, `payment_due_at`, `bank_name`, `bank_account` |
| `unread_count` | Jumlah belum dibaca |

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

## Data mock

Waktu relatif terhadap saat aplikasi dibuka; status dibaca disimpan di memori.

| id | `type` | Judul | Waktu | Dibaca |
|---|---|---|---|---|
| `notif-1` | `auction_schedule` | Jadwal lelang baru | 25 menit lalu | Belum |
| `notif-2` | `auction_won` | Selamat! Anda memenangkan lelang | 3 jam lalu | Belum |
| `notif-3` | `auction_lost` | Lelang telah berakhir | Kemarin | Belum |
| `notif-4` | `deposit_refund` | Deposit dikembalikan | Kemarin | Sudah |
| `notif-5` | `auction_schedule` | Lelang dimulai 1 jam lagi | 4 hari lalu | Sudah |
