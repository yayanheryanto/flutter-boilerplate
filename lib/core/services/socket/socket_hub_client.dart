import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:hive_ce_flutter/hive_flutter.dart';

import 'package:emas/core/constants/constants.dart';

/// Koneksi WebSocket ke SocketHub (server socket lokal, calon backend live
/// auction). Satu koneksi bisa membaca (`subscribe`) dan menulis (`publish`).
///
/// Handshake memakai header `Authorization: Bearer <APP_TOKEN>`. Pesan JSON:
///
/// | Arah | Pesan |
/// |---|---|
/// | server → | `{type: welcome, app: {id, name}}` setelah tersambung |
/// | → server | `{type: subscribe, channel, id}` |
/// | → server | `{type: publish, channel, id, data}` |
/// | server → | `{type: ack, id}`; untuk publish juga `action`, `delivered`, `seq` |
/// | server → | `{type: event, channel, seq, from: {name}, ts, data}` |
/// | server → | `{type: error, error: {...}}` |
/// | → server | `{type: ping, id}` tiap 25 detik, dibalas `pong` |
class SocketHubClient {
  static const _handshakeTimeout = Duration(seconds: 10);
  static const _pingInterval = Duration(seconds: 25);

  static final _channelPattern = RegExp(r'^[A-Za-z0-9._:/-]{1,64}$');

  WebSocket? _socket;
  Timer? _pingTimer;

  /// Naik setiap [connect] / [close]; callback koneksi lama diabaikan.
  int _generation = 0;

  static bool isValidChannel(String channel) => _channelPattern.hasMatch(channel);

  /// Melempar bila handshake gagal ([SocketException], [WebSocketException]
  /// saat ditolak server, [TimeoutException]). [onClosed] dipanggil bila
  /// koneksi putus tanpa [close].
  Future<void> connect({
    required String url,
    required String token,
    required void Function(Map<String, dynamic> message) onMessage,
    required void Function(int? code, String? reason) onClosed,
  }) async {
    close();
    final generation = _generation;

    final handshake = WebSocket.connect(url, headers: {'Authorization': 'Bearer $token'});
    final WebSocket socket;
    try {
      socket = await handshake.timeout(_handshakeTimeout);
    } on TimeoutException {
      // Handshake yang baru selesai setelah timeout tetap harus ditutup.
      unawaited(handshake.then<void>((late) => unawaited(late.close()), onError: (Object _) {}));
      rethrow;
    }
    if (generation != _generation) {
      unawaited(socket.close());
      return;
    }

    _socket = socket;
    _pingTimer = Timer.periodic(_pingInterval, (_) {
      send({'type': 'ping', 'id': 'ping-${DateTime.now().millisecondsSinceEpoch}'});
    });
    socket.listen(
      (dynamic raw) {
        if (generation != _generation) return;
        final message = _decode(raw);
        if (message != null) onMessage(message);
      },
      onError: (Object _) {}, // selalu diikuti onDone
      onDone: () {
        if (generation != _generation) return;
        close();
        onClosed(socket.closeCode, socket.closeReason);
      },
    );
  }

  /// `false` bila sedang tidak tersambung (pesan tidak dikirim).
  bool send(Map<String, dynamic> message) {
    final socket = _socket;
    if (socket == null || socket.readyState != WebSocket.open) return false;
    socket.add(jsonEncode(message));
    return true;
  }

  void close() {
    _generation++;
    _pingTimer?.cancel();
    _pingTimer = null;
    final socket = _socket;
    _socket = null;
    if (socket != null) unawaited(socket.close(WebSocketStatus.normalClosure, 'Selesai'));
  }

  /// Pesan yang bukan objek JSON dibuang.
  static Map<String, dynamic>? _decode(dynamic raw) {
    if (raw is! String) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }
}

/// APP_TOKEN (`wsk_...`) dari Root Console SocketHub, disimpan di HP setelah
/// berhasil tersambung.
///
/// Sengaja **tidak** ditulis di kode: repo ini publik. Nilai awal bisa diisi
/// lewat `--dart-define=SOCKETHUB_TOKEN=wsk_...`.
abstract final class SocketHubToken {
  static const _fromEnvironment = String.fromEnvironment('SOCKETHUB_TOKEN');

  static Box<dynamic> get _box => Hive.box<dynamic>(Constants.settingsBox);

  static String read() => _box.get(Constants.socketHubTokenKey) as String? ?? _fromEnvironment;

  static Future<void> save(String token) => _box.put(Constants.socketHubTokenKey, token);
}
