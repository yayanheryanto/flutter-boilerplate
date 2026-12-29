import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:emas/core/services/socket/socket_hub_client.dart';

part 'stream_test_state.dart';

/// Uji coba SocketHub: sambungkan → `welcome` → `subscribe` channel → terima
/// `event` dan kirim `publish` di koneksi yang sama.
class StreamTestCubit extends Cubit<StreamTestState> {
  static const _maxLog = 200;
  static const _subscribeId = 'sub-1';
  static const _prettyJson = JsonEncoder.withIndent('  ');

  final SocketHubClient _client;

  String _token = '';
  int _publishCount = 0;

  StreamTestCubit(this._client) : super(const StreamTestState());

  Future<void> connect({required String url, required String channel, required String token}) async {
    if (state.status != StreamTestStatus.disconnected) return;
    _token = token;
    emit(StreamTestState(status: StreamTestStatus.connecting, channel: channel, log: state.log));
    _addLog(StreamLogKind.system, 'Menghubungkan ke $url');

    try {
      await _client.connect(url: url, token: token, onMessage: _onMessage, onClosed: _onClosed);
    } catch (error) {
      // Dibatalkan / halaman sudah ditutup selama handshake.
      if (isClosed || state.status != StreamTestStatus.connecting) return;
      _fail(_describe(error));
    }
  }

  void disconnect() {
    _client.close();
    if (state.status == StreamTestStatus.disconnected) return;
    emit(state.copyWith(status: StreamTestStatus.disconnected));
    _addLog(StreamLogKind.system, 'Koneksi diputus');
  }

  /// [input] berupa objek/array JSON dikirim apa adanya; teks biasa menjadi
  /// `{message, at}`. `false` bila tidak terkirim.
  bool publish(String input) {
    final text = input.trim();
    if (text.isEmpty || state.status != StreamTestStatus.subscribed) return false;

    final data = _parseData(text);
    final id = 'pub-${++_publishCount}';
    final sent = _client.send({'type': 'publish', 'channel': state.channel, 'id': id, 'data': data});
    if (sent) {
      _addLog(StreamLogKind.sent, 'Mengirim $id', body: _prettyJson.convert(data));
    } else {
      _addLog(StreamLogKind.error, 'Pesan tidak terkirim: koneksi terputus');
    }
    return sent;
  }

  void clearLog() => emit(state.copyWith(log: const []));

  void _onMessage(Map<String, dynamic> message) {
    if (isClosed) return;
    switch (message['type']) {
      case 'welcome':
        final app = message['app'];
        final name = app is Map ? app['name']?.toString() : null;
        // Token diterima server → simpan agar tidak perlu diisi lagi.
        unawaited(SocketHubToken.save(_token));
        emit(state.copyWith(appName: name));
        _addLog(StreamLogKind.system, 'Terhubung sebagai aplikasi ${name ?? '?'}');
        _client.send({'type': 'subscribe', 'channel': state.channel, 'id': _subscribeId});
      case 'ack':
        if (message['id'] == _subscribeId) {
          emit(state.copyWith(status: StreamTestStatus.subscribed));
          _addLog(StreamLogKind.system, 'Berlangganan #${state.channel}, menunggu event');
        } else if (message['action'] == 'publish') {
          _addLog(
            StreamLogKind.system,
            '${message['id'] ?? 'Pesan'} terkirim ke ${message['delivered']} penerima (seq ${message['seq']})',
          );
        }
      case 'event':
        final from = message['from'];
        final sender = from is Map ? from['name']?.toString() : null;
        _addLog(
          StreamLogKind.event,
          '#${message['channel']} • seq ${message['seq']} • dari ${sender ?? '?'}',
          body: _prettyJson.convert(message['data']),
          at: _parseTimestamp(message['ts']),
        );
      case 'error':
        final text = 'Error server: ${jsonEncode(message['error'])}';
        // Belum berlangganan → subscribe ditolak, tidak ada gunanya tersambung.
        if (state.status == StreamTestStatus.connecting) {
          _client.close();
          _fail(text);
        } else {
          _addLog(StreamLogKind.error, text);
        }
      case 'pong':
        break;
      default:
        _addLog(StreamLogKind.system, 'Pesan lain', body: _prettyJson.convert(message));
    }
  }

  void _onClosed(int? code, String? reason) {
    if (isClosed) return;
    final detail = reason == null || reason.isEmpty ? '' : ': $reason';
    _fail('Koneksi ditutup server (${code ?? '-'}$detail)');
  }

  void _fail(String message) {
    emit(state.copyWith(status: StreamTestStatus.disconnected));
    _addLog(StreamLogKind.error, message);
  }

  void _addLog(StreamLogKind kind, String title, {String? body, DateTime? at}) {
    final entry = StreamLogEntry(kind: kind, title: title, body: body, at: at ?? DateTime.now());
    emit(state.copyWith(log: [entry, ...state.log.take(_maxLog - 1)]));
  }

  static Object _parseData(String text) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map || decoded is List) return decoded as Object;
    } on FormatException {
      // Bukan JSON → teks biasa.
    }
    return {'message': text, 'at': DateTime.now().toUtc().toIso8601String()};
  }

  /// `ts` berupa epoch milidetik atau teks ISO 8601.
  static DateTime? _parseTimestamp(dynamic ts) => switch (ts) {
        final num ms => DateTime.fromMillisecondsSinceEpoch(ms.toInt()),
        final String iso => DateTime.tryParse(iso)?.toLocal(),
        _ => null,
      };

  static String _describe(Object error) => switch (error) {
        TimeoutException() => 'Server tidak merespons dalam 10 detik.',
        SocketException(:final message) => 'Server tidak bisa dihubungi: $message',
        WebSocketException(:final message) => 'Handshake ditolak: $message',
        _ => 'Gagal terhubung: $error',
      };

  @override
  Future<void> close() {
    _client.close();
    return super.close();
  }
}
