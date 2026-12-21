import 'dart:async';
import 'dart:math';

import 'package:emas/core/network/mock/mock_account_state.dart';
import 'package:emas/core/services/socket/app_socket_service.dart';
import 'package:emas/core/services/socket/mock_socket.dart';
import 'package:emas/core/services/token_service.dart';

/// Transport socket palsu: mensimulasikan handshake, autentikasi token,
/// koneksi putus + reconnect bertahap, lalu meneruskan pesan ke room dari
/// [MockSocketRegistry].
class MockSocketService implements AppSocketService {
  MockSocketService(this._registry, this._tokenService);

  final MockSocketRegistry _registry;
  final TokenService _tokenService;
  final _rng = Random();

  final _statusController = StreamController<SocketConnectionStatus>.broadcast();
  final _messageController = StreamController<Map<String, dynamic>>.broadcast();

  SocketConnectionStatus _status = SocketConnectionStatus.disconnected;
  String? _channel;
  MockSocketRoom? _room;
  Timer? _dropTimer;
  int _attempt = 0;
  bool _manuallyClosed = true;

  /// Naik setiap connect/disconnect; handshake lama yang selesai belakangan diabaikan.
  int _generation = 0;

  @override
  SocketConnectionStatus get status => _status;

  @override
  Stream<SocketConnectionStatus> get connectionStatus => _statusController.stream;

  @override
  Stream<Map<String, dynamic>> get messages => _messageController.stream;

  @override
  Future<void> connect(String channel) async {
    _stopRoom();
    _channel = channel;
    _manuallyClosed = false;
    _attempt = 0;
    await _handshake(reconnecting: false);
  }

  Future<void> _handshake({required bool reconnecting}) async {
    final channel = _channel;
    if (channel == null || _manuallyClosed) return;
    final generation = ++_generation;
    _setStatus(reconnecting ? SocketConnectionStatus.reconnecting : SocketConnectionStatus.connecting);

    await Future<void>.delayed(Duration(milliseconds: 500 + _rng.nextInt(600)));
    if (generation != _generation || _manuallyClosed) return;

    final token = await _tokenService.getToken();
    if (generation != _generation || _manuallyClosed) return;
    if (token == null || token.isEmpty) {
      _deliver({'type': 'error', 'code': 'unauthorized', 'message': 'Sesi berakhir, silakan masuk kembali.'});
      _manuallyClosed = true;
      _setStatus(SocketConnectionStatus.disconnected);
      return;
    }

    final room = _room ??= _registry.create(channel, MockSocketClient(userId: _userIdOf(token)), (message) {
      // Pesan saat koneksi putus hilang (seperti jaringan sungguhan).
      if (_status == SocketConnectionStatus.connected) _deliver(message);
    });
    if (room == null) {
      _deliver({'type': 'error', 'code': 'channel_not_found', 'message': 'Room tidak ditemukan.'});
      _manuallyClosed = true;
      _setStatus(SocketConnectionStatus.disconnected);
      return;
    }

    _attempt = 0;
    _setStatus(SocketConnectionStatus.connected);
    if (reconnecting) {
      room.onReconnected();
    } else {
      room.start();
      _scheduleSimulatedDrop(generation);
    }
  }

  /// Sekali per [connect]: koneksi "putus" lalu menyambung ulang otomatis.
  void _scheduleSimulatedDrop(int generation) {
    final after = _registry.simulateDropAfter;
    if (after == null) return;
    _dropTimer?.cancel();
    _dropTimer = Timer(after, () {
      if (generation != _generation || _manuallyClosed) return;
      _scheduleReconnect();
    });
  }

  void _scheduleReconnect() {
    _setStatus(SocketConnectionStatus.reconnecting);
    final delay = SocketBackoff.delay(_attempt++);
    unawaited(Future<void>.delayed(delay, () => _handshake(reconnecting: true)));
  }

  @override
  bool send(Map<String, dynamic> payload) {
    if (_status != SocketConnectionStatus.connected) return false;
    if (payload['type'] == 'ping') return true; // heartbeat: transport mock selalu sehat
    _room?.handleClientMessage(payload);
    return true;
  }

  @override
  Future<void> disconnect() async {
    _manuallyClosed = true;
    _generation++;
    _stopRoom();
    _setStatus(SocketConnectionStatus.disconnected);
  }

  void _stopRoom() {
    _dropTimer?.cancel();
    _room?.stop();
    _room = null;
  }

  /// Token mock berformat `mock-access-<user_id>-<timestamp>` (lihat AuthMockApi).
  static String _userIdOf(String token) {
    return MockAccountState.userIdFromToken(token) ?? 'usr_guest';
  }

  void _deliver(Map<String, dynamic> message) {
    if (!_messageController.isClosed) _messageController.add(message);
  }

  void _setStatus(SocketConnectionStatus status) {
    if (_status == status || _statusController.isClosed) return;
    _status = status;
    _statusController.add(status);
  }
}
