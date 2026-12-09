# Live Auction — Protokol WebSocket

Satu room per lelang. JSON snake_case (sama dengan REST).

```
Kartu / detail lelang (status live) ── Ikut Lelang ──▶ /live-auction/{auction_id}
  └─ connect wss://<host>/ws?channel=live-auction:{auction_id}&token=<access_token>
       ◀── snapshot (state penuh)
       ◀── new_bid / viewer_count / auction_ended                (broadcast, ber-seq)
       ──▶ place_bid {request_id, amount}
       ◀── bid_accepted / bid_rejected {request_id}             (khusus client ini)
       ──▶ ping  ◀── pong                                        (heartbeat)
       ──▶ resync ◀── snapshot                                   (celah seq)
```

## Koneksi

| Hal | Aturan |
|---|---|
| URL | `AppConfig.socketUrl` = `base_url` dengan skema `wss` + path `/ws` (`https://api.example.com` → `wss://api.example.com/ws`) |
| Channel | `live-auction:{auction_id}` (query `channel`) |
| Auth | Access token di query `token` saat handshake. Tanpa / token salah → pesan `error` `unauthorized` lalu ditutup |
| Heartbeat | Client kirim `{"type":"ping"}` tiap 20 detik; server balas `{"type":"pong"}`. Tanpa pong 10 detik → client anggap putus |
| Reconnect | Otomatis, jeda 1 · 2 · 4 · 8 · 16 · 30 detik (±20% acak). Setiap tersambung (ulang) server **wajib** mengirim `snapshot` |
| Background | Aplikasi ke background → client menutup koneksi; kembali ke foreground → connect lagi |
| Selesai | Halaman ditutup → client menutup koneksi |

## Urutan event (`seq`)

- Semua event **broadcast** room membawa `seq` (naik 1 per event dalam room) dan `server_time`.
- Client menyimpan `seq` terakhir dari `snapshot`:
  - `seq` ≤ terakhir → duplikat, diabaikan
  - `seq` = terakhir + 1 → diterapkan
  - `seq` > terakhir + 1 → ada yang terlewat → client kirim `resync`, server balas `snapshot`
- Pesan khusus client (`bid_accepted`, `bid_rejected`, `error`) **tidak** memakai `seq`.

## Server → Client

### `snapshot`
Dikirim saat connect, reconnect, dan setelah `resync`.
```json
{
  "type": "snapshot",
  "seq": 12,
  "server_time": "2026-12-08T13:40:05+07:00",
  "auction": {
    "auction_id": "AUC-MM4-001",
    "lot_number": "1",
    "name": "DAIHATSU GRAND MAX BV - 1.3",
    "year": "2021",
    "location": "Mega Finance Fatmawati"
  },
  "status": "live",
  "base_price": 106000000,
  "current_price": 107000000,
  "min_increment": 500000,
  "min_next_bid": 107500000,
  "viewer_count": 31,
  "ends_at": "2026-12-08T13:41:50+07:00",
  "my_bidder_id": "bdr_usr_verified",
  "bids": [
    {
      "bid_id": "bid-AUC-MM4-001-3",
      "amount": 107000000,
      "bidder_id": "bdr_bp",
      "bidder_name": "BP.",
      "bidder_type": "online",
      "created_at": "2026-12-08T13:40:01+07:00"
    }
  ],
  "winning_bid": null
}
```

| Field | Keterangan |
|---|---|
| `status` | `live` / `ended` |
| `min_increment` | Kelipatan kenaikan penawaran; tampil "Tawar dengan kelipatan Rp500.000 dari nilai top bidder" |
| `min_next_bid` | Penawaran minimum berikutnya = top bidder + `min_increment`; nominal yang dikirim tombol "Tawar Lot …" |
| `ends_at` | Waktu berakhir lelang (jam server). Lelang berakhir pada waktu ini; aplikasi menghitung sisa waktu dengan koreksi `server_time` − jam HP |
| `my_bidder_id` | `bidder_id` user yang login (dari token). Bid dengan `bidder_id` ini tampil sebagai **Your Bid** |
| `bids` | Terbaru di depan (maks. 50) |
| `bidder_type` | `online` / `floor` |
| `winning_bid` | Terisi bila `status` = `ended` |

### `new_bid`
```json
{
  "type": "new_bid", "seq": 13, "server_time": "…",
  "bid": { "bid_id": "…", "amount": 107500000, "bidder_id": "bdr_cw", "bidder_name": "CW.", "bidder_type": "floor", "created_at": "…" },
  "current_price": 107500000,
  "min_next_bid": 108000000
}
```
Dikirim ke semua peserta, termasuk untuk bid milik sendiri.

### `bid_accepted` / `bid_rejected` (khusus pengirim)
```json
{ "type": "bid_accepted", "server_time": "…", "request_id": "1733640005123456-1", "bid_id": "bid-AUC-MM4-001-4" }
```
```json
{ "type": "bid_rejected", "server_time": "…", "request_id": "1733640005123456-1",
  "reason": "bid_too_low", "message": "Penawaran minimal Rp108.000.000.", "min_next_bid": 108000000 }
```

| `reason` | Arti |
|---|---|
| `bid_too_low` | Di bawah `min_next_bid` (sudah disalip) |
| `auction_ended` | Lelang sudah berakhir |
| `not_eligible` | User tidak boleh menawar (belum KYC / belum beli NPL) |
| `rate_limited` | Terlalu cepat (< 1 detik dari tawaran sebelumnya) |

### `viewer_count`
```json
{ "type": "viewer_count", "seq": 14, "server_time": "…", "count": 33 }
```

### `auction_ended`
Dikirim server saat `ends_at` tercapai; ini penutupan resmi (penawaran setelahnya ditolak `auction_ended`).
```json
{ "type": "auction_ended", "seq": 16, "server_time": "…", "winning_bid": { "bid_id": "…", "amount": 108000000, "bidder_id": "bdr_usr_verified", "bidder_name": "ANDA", "bidder_type": "online", "created_at": "…" } }
```
`winning_bid` `null` bila tidak ada penawaran.

### `error`
```json
{ "type": "error", "code": "unauthorized", "message": "Sesi berakhir, silakan masuk kembali." }
```
`code`: `unauthorized`, `channel_not_found`, `auction_not_started`.

### `pong`
Balasan `ping`; tidak diteruskan ke fitur.

## Client → Server

| Pesan | Keterangan |
|---|---|
| `{"type":"place_bid","request_id":"…","amount":108000000}` | `request_id` unik per tawaran; dibalas `bid_accepted` / `bid_rejected` dengan `request_id` sama |
| `{"type":"resync"}` | Minta `snapshot` ulang |
| `{"type":"ping"}` | Heartbeat |

## Perilaku Aplikasi
- Di atas tabel penawaran: "Tawar dengan kelipatan {min_increment} dari nilai top bidder". Tabel 5 penawaran teratas: kolom kiri COUNT · Floor Bidder · Online Bidder, kolom kanan nominal + jenis penawar (Your Bid berlatar krem).
- Saat halaman dibuka, aplikasi juga memanggil `GET /auctions/{auction_id}` (REST, paralel dengan socket) untuk kartu info: foto utama (tap → layar penuh), spesifikasi ringkas (`No Polisi`, `Kilometer`, `Tanggal STNK` → "Masa Berlaku STNK"; bila tidak ada, 3 spesifikasi pertama) dan grade. Selama dimuat tampil skeleton; gagal → placeholder.
- Tombol "Tawar Lot {lot_number}" (mengirim `min_next_bid`) aktif hanya saat room `live` (termasuk 15 detik terakhir), koneksi tersambung, dan tidak sedang menunggu balasan tawaran.
- Setelah menawar, tombol loading sampai `bid_accepted` / `bid_rejected`. Tanpa balasan 10 detik, atau koneksi putus saat menunggu → toast "Periksa riwayat penawaran sebelum menawar lagi" (tawaran mungkin sudah masuk).
- `bid_rejected` → toast berisi `message`; `min_next_bid` diperbarui.
- Chip koneksi di app bar: Menghubungkan… / Terhubung / Menghubungkan ulang… / Terputus / Berakhir.
- **Segera berakhir** dihitung aplikasi, bukan dikirim server: saat sisa waktu menurut `ends_at` (terkoreksi jam server) ≤ 15 detik, muncul banner hitung mundur "Lelang akan segera berakhir dalam N detik". Penawaran tetap boleh sampai server mengirim `auction_ended`.
- `error` → pesan merah di halaman, tombol "Tidak Dapat Menawar".

## Mock (`AppConfig.useMock`)
- `MockSocketService` (core) + room `LiveAuctionMockSocket` (fitur), didaftarkan di `lib/app/di/mock_module.dart`.
- State lelang (tawaran, harga, `seq`) hidup per lelang selama aplikasi berjalan, terlepas dari koneksi: keluar room lalu masuk lagi → snapshot berisi tawaran Anda; bidder lain tetap menawar saat Anda di luar room. Dipakai juga untuk `my_participation` di REST.
- Room tersedia untuk lelang yang sedang berlangsung di mock lelang: `AUC-MM4-001`, `AUC-MM4-002`, `AUC-MM2-001`.
- **Mencoba akhir lelang:** `AUC-MM4-002` (Toyota Avanza) berakhir **3 menit setelah aplikasi dibuka** → banner "segera berakhir" di 15 detik terakhir, lalu `auction_ended` dan tombol "Lelang Berakhir". Setelah itu lelang hilang dari daftar dan detailnya tampil "Lelang Selesai". Restart aplikasi untuk mengulang.
- Nama, tahun, harga dasar, lokasi & jadwal diambil dari mock lelang (`AuctionMockApi.liveRoomInfo`), jadi sama dengan `GET /auctions/{auction_id}`. `ends_at` = `end_at` lelang (lelang berlangsung: mulai 1 jam lalu, selesai 2 jam lagi); `auction_ended` dikirim saat itu.
- Lelang belum mulai → `error` `auction_not_started`; id tidak dikenal → `error` `channel_not_found`; sudah lewat `end_at` → snapshot `status: ended`.
- Bidder lain menawar tiap 4–8 detik; setelah user menawar, 70% kemungkinan disalip dalam 2–5 detik.
- Kelipatan: Rp500.000 (harga ≥ Rp50 juta), Rp100.000 (di bawahnya).
- Nomor lot = angka di akhir `auction_id` (`AUC-MM4-001` → Lot 1, `AUC-MM4-012` → Lot 12).
- Validasi: `bid_too_low`, `auction_ended`, `rate_limited`.
- Koneksi sengaja diputus sekali 40 detik setelah masuk → reconnect otomatis → `snapshot` baru (pesan selama terputus hilang, `seq` tetap naik).
- Tanpa token login → `error` `unauthorized`.
- `bidder_id` user = `bdr_<user_id>` (user_id dibaca dari token mock).
