import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/inbox/domain/entities/inbox_notification.dart';
import 'package:emas/features/inbox/domain/usecases/inbox_usecases.dart';

part 'inbox_state.dart';

/// Halaman Notifikasi: muat daftar per halaman ([perPage]) + infinite scroll,
/// tandai dibaca (satu / semua).
///
/// Tandai dibaca bersifat optimis: UI langsung berubah; bila request gagal,
/// status dikembalikan saat muat ulang berikutnya.
@injectable
class InboxCubit extends Cubit<InboxState> {
  static const int perPage = 10;

  final GetNotificationsUseCase _getNotifications;
  final MarkNotificationReadUseCase _markRead;
  final MarkAllNotificationsReadUseCase _markAllRead;

  /// Penanda muat halaman 1 terakhir; hasil halaman lama diabaikan.
  int _generation = 0;

  InboxCubit(this._getNotifications, this._markRead, this._markAllRead) : super(const InboxLoading());

  /// Muat awal (dengan skeleton) atau pull-to-refresh (data lama tetap tampil),
  /// selalu dari halaman 1.
  Future<void> load() async {
    final generation = ++_generation;
    if (state is! InboxLoaded) emit(const InboxLoading());
    final result = await _getNotifications((page: 1, perPage: perPage));
    if (isClosed || generation != _generation) return;
    result.fold(
      (failure) {
        // Gagal refresh → tetap tampilkan data lama.
        if (state is! InboxLoaded) emit(InboxFailure(failure.message));
      },
      (page) => emit(
        InboxLoaded(page.items, unreadCount: page.unreadCount, page: page.page, hasMore: page.hasMore),
      ),
    );
  }

  /// Halaman berikutnya (scroll mendekati bawah / tombol Coba lagi).
  Future<void> loadMore() async {
    final current = state;
    if (current is! InboxLoaded || !current.hasMore || current.isLoadingMore) return;
    final generation = _generation;
    emit(current.copyWith(isLoadingMore: true, loadMoreFailed: false));

    final result = await _getNotifications((page: current.page + 1, perPage: perPage));
    final latest = state;
    if (isClosed || generation != _generation || latest is! InboxLoaded) return;
    result.fold(
      (_) => emit(latest.copyWith(isLoadingMore: false, loadMoreFailed: true)),
      (page) => emit(
        latest.copyWith(
          // Notifikasi baru bisa menggeser halaman → buang duplikat.
          items: [...latest.items, ...page.items.where((n) => latest.items.every((m) => m.id != n.id))],
          unreadCount: page.unreadCount,
          page: page.page,
          hasMore: page.hasMore,
          isLoadingMore: false,
        ),
      ),
    );
  }

  Future<void> markRead(String id) async {
    final current = state;
    if (current is! InboxLoaded) return;
    final target = current.items.where((n) => n.id == id).firstOrNull;
    if (target == null || target.isRead) return;

    emit(
      current.copyWith(
        items: [for (final n in current.items) n.id == id ? n.markedRead() : n],
        unreadCount: (current.unreadCount - 1).clamp(0, current.unreadCount),
      ),
    );
    await _markRead(id);
  }

  Future<void> markAllRead() async {
    final current = state;
    if (current is! InboxLoaded || current.unreadCount == 0) return;

    // Halaman yang belum dimuat ikut dibaca di server; saat dimuat sudah `is_read`.
    emit(current.copyWith(items: [for (final n in current.items) n.markedRead()], unreadCount: 0));
    await _markAllRead();
  }
}
