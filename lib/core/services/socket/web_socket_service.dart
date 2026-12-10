import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import 'package:emas/core/config/app_config.dart';
import 'package:emas/core/services/socket/app_socket_service.dart';
import 'package:emas/core/services/token_service.dart';

/// WebSocket sungguhan ke `AppConfig.socketUrl`.
///
/// - Autentikasi: `?token=<access token>&channel=<channel>` saat handshake
///   (header kustom tidak didukung semua platform).
/// - Heartbeat: kirim `{"type":"ping"}` tiap [_pingInterval]; tanpa `pong`
///   dalam [_pongTimeout] → koneksi dianggap mati → reconnect.
/// - Reconnect otomatis dengan [SocketBackoff] sampai [disconnect] dipanggil.
class WebSocketService implements AppSocketService {
  WebSocketService(this._tokenService);

  final TokenService _tokenService;

  static const _pingInterval = Duration(seconds: 20);
  static const _pongTimeout = Duration(seconds: 10);

  final _statusController = StreamController<SocketConnectionStatus>.broadcast();
  final _messageController = StreamController<Map<String, dynamic>>.broadcast();

  SocketConnectionStatus _status = SocketConnectionStatus.disconnected;
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _pingTimer;
  Timer? _pongTimer;
  Timer? _reconnectTimer;

  String? _channelName;
  int _attempt = 0;
  bool _manuallyClosed = true;

  /// Naik setiap connect/disconnect; proses lama yang selesai belakangan diabaikan.
  int _generation = 0;

  @override
  SocketConnectionStatus get status => _status;

  @override
  Stream<SocketConnectionStatus> get connectionStatus => _statusController.stream;

  @override
  Stream<Map<String, dynamic>> get messages => _messageController.stream;

  @override
  Future<void> connect(String channel) async {
    await _close();
    _channelName = channel;
    _manuallyClosed = false;
    _attempt = 0;
    await _open(reconnecting: false);
  }

  Future<void> _open({required bool reconnecting}) async {
    final channelName = _channelName;
    if (channelName == null || _manuallyClosed) return;
    final generation = ++_generation;
    _setStatus(reconnecting ? SocketConnectionStatus.reconnecting : SocketConnectionStatus.connecting);

    final token = await _tokenService.getToken();
    final uri = Uri.parse(AppConfig.socketUrl).replace(
      queryParameters: {'channel': channelName, 'token': ?token},
    );

    final WebSocketChannel channel;
    try {
      channel = WebSocketChannel.connect(uri);
      await channel.ready;
    } on Object {
      if (generation == _generation) _scheduleReconnect();
      return;
    }
    if (generation != _generation || _manuallyClosed) {
      unawaited(channel.sink.close());
      return;
    }

    _channel = channel;
    _attempt = 0;
    _setStatus(SocketConnectionStatus.connected);
    _subscription = channel.stream.listen(
      _onData,
      onError: (Object _) => _onConnectionLost(generation),
      onDone: () => _onConnectionLost(generation),
    );
    _startHeartbeat(generation);
  }

  void _onData(dynamic raw) {
    final Map<String, dynamic> message;
    try {
      final decoded = jsonDecode(raw as String);
      if (decoded is! Map<String, dynamic>) return;
      message = decoded;
    } on Object {
      return; // pesan rusak dibuang, koneksi tetap jalan
    }
    if (message['type'] == 'pong') {
      _pongTimer?.cancel();
      return;
    }
    if (!_messageController.isClosed) _messageController.add(message);
  }

  void _startHeartbeat(int generation) {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(_pingInterval, (_) {
      if (!send(const {'type': 'ping'})) return;
      _pongTimer?.cancel();
      _pongTimer = Timer(_pongTimeout, () => _onConnectionLost(generation));
    });
  }

  void _onConnectionLost(int generation) {
    if (generation != _generation || _manuallyClosed) return;
    unawaited(_teardownChannel());
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_manuallyClosed) return;
    _setStatus(SocketConnectionStatus.reconnecting);
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(SocketBackoff.delay(_attempt++), () => unawaited(_open(reconnecting: true)));
  }

  @override
  bool send(Map<String, dynamic> payload) {
    final channel = _channel;
    if (_status != SocketConnectionStatus.connected || channel == null) return false;
    channel.sink.add(jsonEncode(payload));
    return true;
  }

  @override
  Future<void> disconnect() async {
    await _close();
    _setStatus(SocketConnectionStatus.disconnected);
  }

  Future<void> _close() async {
    _manuallyClosed = true;
    _generation++;
    _reconnectTimer?.cancel();
    await _teardownChannel();
  }

  Future<void> _teardownChannel() async {
    _pingTimer?.cancel();
    _pongTimer?.cancel();
    // Ambil & kosongkan field dulu (sinkron) agar teardown tidak dobel.
    final cancelled = _subscription?.cancel();
    _subscription = null;
    final channel = _channel;
    _channel = null;
    await cancelled;
    await channel?.sink.close();
  }

  void _setStatus(SocketConnectionStatus status) {
    if (_status == status || _statusController.isClosed) return;
    _status = status;
    _statusController.add(status);
  }
}
