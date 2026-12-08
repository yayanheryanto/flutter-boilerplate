/// Abstraksi koneksi socket generik (satu channel aktif per koneksi).
///
/// Implementasi:
/// - `WebSocketService` — WebSocket sungguhan (reconnect otomatis + heartbeat)
/// - `MockSocketService` — backend palsu untuk dev (`AppConfig.useMock`)
///
/// Dipilih di `SocketModule` sehingga datasource/bloc tidak perlu tahu.
library;

import 'dart:math';

/// Status koneksi socket, dipakai UI untuk indikator
/// Terhubung / Menghubungkan / Menghubungkan ulang / Terputus.
enum SocketConnectionStatus {
  disconnected,
  connecting,
  connected,
  reconnecting,
}

abstract class AppSocketService {
  /// Status koneksi saat ini.
  SocketConnectionStatus get status;

  /// Stream perubahan status koneksi.
  Stream<SocketConnectionStatus> get connectionStatus;

  /// Stream pesan dari server (JSON sudah didecode; pesan rusak dibuang,
  /// `pong` heartbeat tidak diteruskan).
  Stream<Map<String, dynamic>> get messages;

  /// Membuka koneksi ke [channel], mis. `live-auction:AUC-MM4-001`.
  ///
  /// Token login diambil sendiri oleh implementasi. Bila koneksi putus tanpa
  /// [disconnect], implementasi menyambung ulang otomatis (status
  /// `reconnecting`, jeda bertahap) dan server mengirim `snapshot` lagi.
  Future<void> connect(String channel);

  /// Mengirim payload ke server. `false` bila sedang tidak terhubung
  /// (payload tidak dikirim).
  bool send(Map<String, dynamic> payload);

  /// Menutup koneksi (tanpa reconnect).
  Future<void> disconnect();
}

/// Jeda reconnect bertahap: 1, 2, 4, 8, 16, lalu maks. 30 detik, ±20% acak
/// agar banyak client tidak menyambung ulang bersamaan.
class SocketBackoff {
  SocketBackoff._();

  static final _rng = Random();

  static Duration delay(int attempt) {
    final seconds = min(30, 1 << min(attempt, 5));
    final jitter = 0.8 + _rng.nextDouble() * 0.4;
    return Duration(milliseconds: (seconds * 1000 * jitter).round());
  }
}
