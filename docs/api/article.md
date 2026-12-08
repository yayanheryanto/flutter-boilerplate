# API Artikel — Kontrak & Mock

Path: `lib/features/article/data/datasources/article_endpoints.dart` · Mock:
`lib/features/article/data/mock/article_mock_api.dart`.

Respons sukses memakai amplop `{ "reff_no", "response" }` (lihat
[`auth.md`](auth.md) → format respons).

## Alur

```
Dashboard (tab Beranda) ──GET /articles?page=1&per_page=5──▶ bagian "Artikel" (5 artikel terbaru)
     │  tap kartu
     ▼
/article/:id ──GET /articles/{id}──▶ gambar, kategori, judul, penulis, tanggal, isi

Dashboard ── "Lihat Semua" ──▶ /articles ──GET /articles?page=1&per_page=10──▶ 10 artikel pertama
     scroll ke bawah ──GET /articles?page=2&per_page=10──▶ ditambahkan di bawah (dst. selama has_more)
     tap kartu ──▶ /article/:id
```

- Pull-to-refresh di tab Beranda memuat ulang artikel (bersama promo).
- Saat memuat tampil skeleton; gagal → pesan + tombol "Coba lagi"; daftar
  kosong → bagian Artikel disembunyikan.
- Halaman semua artikel (`/articles`): kartu sama dengan dashboard, skeleton
  saat memuat, pull-to-refresh, gagal → pesan + "Coba lagi", kosong →
  *Belum ada artikel*. Pagination 10 per halaman (infinite scroll): halaman
  berikutnya dimuat saat scroll mendekati bawah, skeleton di bawah daftar
  selama memuat, gagal → "Coba lagi" di bawah daftar. Pull-to-refresh
  memuat ulang dari halaman 1.
- Halaman detail selalu mengambil data berdasarkan `id`, jadi bisa dibuka
  langsung lewat deep link `/article/article-1`.

## `GET /articles`

| Query | Keterangan |
|---|---|
| `page` | Halaman, mulai `1` (default `1`) |
| `per_page` | Item per halaman (default `10`, maks. `50`); dashboard `5`, halaman semua artikel `10` |

Respons `200` — urut dari yang terbaru, **tanpa** `content`:

```json
{
  "reff_no": "79465b44-3f8e-4b9c-b43b-1626cea61ee6",
  "response": {
    "items": [
      {
        "id": "article-1",
        "category": "TIPS",
        "title": "Tips Aman Ikut Lelang Kendaraan Online untuk Pemula",
        "summary": "Langkah sederhana yang perlu kamu lakukan sebelum mulai menawar kendaraan di lelang online.",
        "image_url": "https://picsum.photos/seed/emas-article-1/800/500",
        "author": "Tim EMAS",
        "published_at": "2026-11-28T09:00:00.000",
        "read_minutes": 5
      }
    ],
    "pagination": { "page": 1, "per_page": 10, "total": 25, "has_more": true }
  }
}
```

| Field | Keterangan |
|---|---|
| `category` | Ditampilkan huruf besar, warna biru |
| `image_url` | Gambar kartu (kiri) & header detail |
| `published_at` | ISO 8601 → "28 November 2026" |
| `read_minutes` | → "baca 5 menit" |
| `summary` | Ringkasan (belum ditampilkan di kartu) |
| `pagination.page` / `pagination.per_page` | Halaman & ukuran halaman yang dikembalikan |
| `pagination.total` | Jumlah semua artikel |
| `pagination.has_more` | Masih ada halaman berikutnya (aplikasi berhenti memuat bila `false`) |

## `GET /articles/{id}`

Respons `200` — objek artikel seperti di atas **plus** `content`:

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

## Data mock

| id | Kategori | Judul | Terbit |
|---|---|---|---|
| `article-1` | TIPS | Tips Aman Ikut Lelang Kendaraan Online untuk Pemula | 28 Nov 2026 |
| `article-2` | FINANSIAL | Mengenal Aset NPL dan Peluangnya bagi Pembeli | 20 Nov 2026 |
| `article-3` | EDUKASI | Cara Membaca Laporan Kondisi Kendaraan Lelang | 12 Nov 2026 |
| `article-4` | FINANSIAL | Atur Anggaran Sebelum Menawar: Hitung Biaya Tambahan | 5 Nov 2026 |
| `article-5` | TIPS | 5 Kesalahan yang Sering Dilakukan Peserta Lelang Baru | 29 Okt 2026 |
| `article-6` | EDUKASI | Apa Itu Deposit Lelang dan Kapan Dikembalikan? | 21 Okt 2026 |
| `article-7` | FINANSIAL | Membandingkan Harga Lelang dengan Harga Pasar | 14 Okt 2026 |
| `article-8` | TIPS | Persiapan Dokumen Setelah Memenangkan Lelang | 6 Okt 2026 |

Ditambah 17 artikel singkat `article-9` … `article-25` (terbit mundur seminggu
sekali dari 29 Sep 2026) agar pagination terlihat: total 25 → halaman 1–2 berisi
10, halaman 3 berisi 5. Dashboard menampilkan 5 teratas. Gambar dari `picsum.photos` (butuh internet).
