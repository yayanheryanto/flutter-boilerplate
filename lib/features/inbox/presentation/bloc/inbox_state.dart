part of 'inbox_cubit.dart';

sealed class InboxState extends Equatable {
  const InboxState();

  @override
  List<Object?> get props => [];
}

final class InboxLoading extends InboxState {
  const InboxLoading();
}

final class InboxLoaded extends InboxState {
  final List<InboxNotification> items;

  /// Semua notifikasi belum dibaca dari server (termasuk halaman yang belum dimuat).
  final int unreadCount;

  /// Halaman terakhir yang sudah dimuat.
  final int page;
  final bool hasMore;
  final bool isLoadingMore;

  /// Memuat halaman berikutnya gagal → "Coba lagi" di bawah daftar.
  final bool loadMoreFailed;

  const InboxLoaded(
    this.items, {
    required this.unreadCount,
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  InboxLoaded copyWith({
    List<InboxNotification>? items,
    int? unreadCount,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) =>
      InboxLoaded(
        items ?? this.items,
        unreadCount: unreadCount ?? this.unreadCount,
        page: page ?? this.page,
        hasMore: hasMore ?? this.hasMore,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
      );

  @override
  List<Object?> get props => [items, unreadCount, page, hasMore, isLoadingMore, loadMoreFailed];
}

final class InboxFailure extends InboxState {
  final String message;

  const InboxFailure(this.message);

  @override
  List<Object?> get props => [message];
}
