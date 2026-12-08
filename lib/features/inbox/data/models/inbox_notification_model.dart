import 'package:emas/core/network/models/pagination_model.dart';
import 'package:emas/features/inbox/domain/entities/inbox_notification.dart';

/// Satu item notifikasi.
///
/// ```json
/// {
///   "id": "notif-1",
///   "type": "auction_won",
///   "title": "Selamat! Anda memenangkan lelang",
///   "message": "Anda menjadi pemenang lelang HONDA BEAT 2022 …",
///   "created_at": "2026-12-02T09:15:00.000",
///   "is_read": false,
///   "data": { "auction_id": "auc-12", "auction_name": "HONDA BEAT 2022", "amount": "12500000" }
/// }
/// ```
/// `type`: `auction_schedule` | `auction_won` | `auction_lost` | `deposit_refund`.
class InboxNotificationModel {
  final String id;
  final String type;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final Map<String, String> data;

  const InboxNotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.isRead,
    required this.data,
  });

  factory InboxNotificationModel.fromJson(Map<String, dynamic> json) => InboxNotificationModel(
        id: json['id'] as String,
        type: json['type'] as String? ?? '',
        title: json['title'] as String? ?? '',
        message: json['message'] as String? ?? '',
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
        isRead: json['is_read'] as bool? ?? false,
        data: {
          for (final e in ((json['data'] as Map<String, dynamic>?) ?? const {}).entries)
            if (e.value != null) e.key: e.value.toString(),
        },
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'message': message,
        'created_at': createdAt.toIso8601String(),
        'is_read': isRead,
        'data': data,
      };

  InboxNotification toEntity() => InboxNotification(
        id: id,
        type: switch (type) {
          'auction_schedule' => InboxNotificationType.auctionSchedule,
          'auction_won' => InboxNotificationType.auctionWon,
          'auction_lost' => InboxNotificationType.auctionLost,
          'deposit_refund' => InboxNotificationType.depositRefund,
          _ => InboxNotificationType.other,
        },
        title: title,
        message: message,
        createdAt: createdAt,
        isRead: isRead,
        data: data,
      );
}

/// Isi `response` dari `GET /notifications`:
/// `{ "items": [ … ], "unread_count": 2 }` (urut terbaru dulu).
/// `response` dari `GET /notifications?page=&per_page=`:
/// `{ "items": [...], "unread_count": 3, "pagination": { "page": 1, "per_page": 10, "total": 25, "has_more": true } }`.
/// `unread_count` = semua notifikasi belum dibaca (bukan hanya halaman ini).
class InboxListModel {
  final List<InboxNotificationModel> items;
  final int unreadCount;
  final PaginationModel pagination;

  const InboxListModel({required this.items, required this.unreadCount, required this.pagination});

  factory InboxListModel.fromJson(Map<String, dynamic> json) {
    final items = ((json['items'] as List<dynamic>?) ?? const [])
        .map((e) => InboxNotificationModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return InboxListModel(
      items: items,
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? items.where((e) => !e.isRead).length,
      pagination: PaginationModel.fromJson(json['pagination'], itemCount: items.length),
    );
  }

  InboxPage toEntity() => InboxPage(
        items: items.map((e) => e.toEntity()).toList(growable: false),
        page: pagination.page,
        hasMore: pagination.hasMore,
        unreadCount: unreadCount,
      );
}
