# API Artikel — Kontrak

Path: `lib/features/article/data/datasources/article_endpoints.dart`.
**Backend asli, tanpa mock** (`/api/v1/articles`).

Respons sukses memakai amplop `{ "reff_no", "response" }` (lihat
[`auth.md`](auth.md) → format respons).

## Alur

```
Dashboard (tab Beranda) ──GET /articles?page=1&per_page=5──▶ bagian "Artikel" (5 artikel terbaru)
     │  tap kartu
     ▼
/article/:id ──(isi dari daftar, atau GET /articles/{id})──▶ gambar, kategori, judul, penulis, tanggal, isi

Dashboard ── "Lihat Semua" ──▶ /articles ──GET /articles?page=1&per_page=10──▶ semua artikel
     tap kartu ──▶ /article/:id
```

- Pull-to-refresh di tab Beranda memuat ulang artikel (bersama promo).
- Saat memuat tampil skeleton; gagal → pesan + tombol "Coba lagi"; daftar
  kosong → bagian Artikel disembunyikan.
- Halaman semua artikel (`/articles`): kartu sama dengan dashboard, skeleton
  saat memuat, pull-to-refresh, gagal → pesan + "Coba lagi", kosong →
  *Belum ada artikel*. Infinite scroll sudah ada di aplikasi, tapi belum
  aktif sampai backend mendukung pagination.
- Halaman detail memakai artikel dari daftar bila `content`-nya sudah ikut di
  `GET /articles`. Bila tidak (atau dibuka langsung lewat deep link
  `/article/article-1`), data diambil dari `GET /articles/{id}`.

## `GET /articles`

| Query | Keterangan |
|---|---|
| `page` | Halaman, mulai `1` (default `1`) |
| `per_page` | Item per halaman (default `10`, maks. `50`); dashboard `5`, halaman semua artikel `10` |

Respons `200` — `response` langsung berupa **array**, urut dari yang terbaru.
`content` ikut dikirim, jadi halaman detail tidak memanggil `GET /articles/{id}`.

Backend belum mendukung pagination: semua artikel dikirim sekaligus. Dashboard
menampilkan 5 teratas, halaman semua artikel menampilkan semuanya.

```json
{
  "reff_no": "79465b44-3f8e-4b9c-b43b-1626cea61ee6",
  "response": [
    {
      "id": "01a2a1c4-60be-712b-9612-ca9ea6232569",
      "category": "BERITA",
      "title": "Cara Memantau Jadwal Lelang Kendaraan di Aplikasi EMAS",
      "summary": "Pantau jadwal lelang, simpan sesi favorit, dan siapkan dokumen…",
      "image_url": "https://picsum.photos/seed/emas-article-2/800/500",
      "author": "Tim EMAS",
      "published_at": "2026-12-22T09:00:00.000",
      "read_minutes": 5,
      "content": "Paragraf 1…\n\nParagraf 2…"
    }
  ]
}
```

| Field | Keterangan |
|---|---|
| `category` | Ditampilkan huruf besar, warna biru |
| `image_url` | Gambar kartu (kiri) & header detail |
| `published_at` | ISO 8601 → "28 November 2026" |
| `read_minutes` | → "baca 5 menit" |
| `summary` | Ringkasan (belum ditampilkan di kartu) |

## `GET /articles/{id}`

Respons `200` — objek artikel seperti di atas:

```json
{
  "reff_no": "79465b44-3f8e-4b9c-b43b-1626cea61ee6",
  "response": {
    "id": "article-1",
    "category": "TIPS",
    "title": "Tips Aman Ikut Lelang Kendaraan Online untuk Pemula",
    "summary": "Langkah sederhana yang perlu kamu lakukan sebelum mulai menawar kendaraan di lelang online.",
    "image_url": "https://picsum.photos/seed/emas-article-1/800/500",
    "author": "Tim EMAS",
    "published_at": "2026-11-28T09:00:00.000",
    "read_minutes": 5,
    "content": "Lelang online membuka kesempatan…\n\nPertama, pastikan akunmu sudah terverifikasi…"
  }
}
```

`content` teks biasa; paragraf dipisah baris kosong (`\n\n`).

| Status | `code` | Kapan |
|---|---|---|
| 404 | `ARTICLE_NOT_FOUND` | Artikel tidak ditemukan |
