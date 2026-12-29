part of 'stream_test_cubit.dart';

enum StreamTestStatus { disconnected, connecting, subscribed }

enum StreamLogKind { system, event, sent, error }

/// Satu baris log di halaman Stream.
class StreamLogEntry extends Equatable {
  final StreamLogKind kind;
  final String title;

  /// Isi `data` event / pesan terkirim (JSON), bila ada.
  final String? body;
  final DateTime at;

  const StreamLogEntry({required this.kind, required this.title, required this.at, this.body});

  @override
  List<Object?> get props => [kind, title, body, at];
}

class StreamTestState extends Equatable {
  final StreamTestStatus status;
  final String channel;

  /// Nama aplikasi pemilik token (dari pesan `welcome`).
  final String? appName;

  /// Terbaru di atas.
  final List<StreamLogEntry> log;

  const StreamTestState({
    this.status = StreamTestStatus.disconnected,
    this.channel = '',
    this.appName,
    this.log = const [],
  });

  StreamTestState copyWith({
    StreamTestStatus? status,
    String? channel,
    String? appName,
    List<StreamLogEntry>? log,
  }) =>
      StreamTestState(
        status: status ?? this.status,
        channel: channel ?? this.channel,
        appName: appName ?? this.appName,
        log: log ?? this.log,
      );

  @override
  List<Object?> get props => [status, channel, appName, log];
}
