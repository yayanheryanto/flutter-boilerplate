import 'package:equatable/equatable.dart';

/// Jenis notifikasi di halaman Notifikasi.
enum InboxNotificationType {
  /// Jadwal / waktu lelang terbaru.
  auctionSchedule,

  /// Menang lelang yang diikuti.
  auctionWon,

  /// Tidak menang lelang yang diikuti.
  auctionLost,

  /// Pengembalian deposit lelang.
  depositRefund,

  /// Jenis baru dari backend yang belum dikenal aplikasi.
  other,
}

class InboxNotification extends Equatable {
  final String id;
  final InboxNotificationType type;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  /// Data tambahan per jenis, mis. `auction_id`, `auction_name`, `amount`.
  final Map<String, String> data;

  const InboxNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.isRead,
    this.data = const {},
  });

  InboxNotification markedRead() => InboxNotification(
        id: id,
        type: type,
        title: title,
        message: message,
        createdAt: createdAt,
        isRead: true,
        data: data,
      );

  @override
  List<Object?> get props => [id, type, title, message, createdAt, isRead, data];
}

/// Satu halaman `GET /notifications?page=&per_page=`.
class InboxPage extends Equatable {
  final List<InboxNotification> items;
  final int page;
  final bool hasMore;

  /// Jumlah semua notifikasi belum dibaca (bukan hanya di halaman ini).
  final int unreadCount;

  const InboxPage({required this.items, required this.page, required this.hasMore, required this.unreadCount});

  @override
  List<Object?> get props => [items, page, hasMore, unreadCount];
}
