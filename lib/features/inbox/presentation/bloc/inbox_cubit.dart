import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/inbox/domain/entities/inbox_notification.dart';
import 'package:emas/features/inbox/domain/usecases/inbox_usecases.dart';

part 'inbox_state.dart';

/// Halaman Notifikasi: muat daftar, tandai dibaca (satu / semua).
///
/// Tandai dibaca bersifat optimis: UI langsung berubah; bila request gagal,
/// status dikembalikan saat muat ulang berikutnya.
@injectable
class InboxCubit extends Cubit<InboxState> {
  final GetNotificationsUseCase _getNotifications;
  final MarkNotificationReadUseCase _markRead;
  final MarkAllNotificationsReadUseCase _markAllRead;

  InboxCubit(this._getNotifications, this._markRead, this._markAllRead) : super(const InboxLoading());

  /// Muat awal (dengan skeleton) atau pull-to-refresh (data lama tetap tampil).
  Future<void> load() async {
    if (state is! InboxLoaded) emit(const InboxLoading());
    final result = await _getNotifications();
    if (isClosed) return;
    result.fold(
      (failure) {
        // Gagal refresh → tetap tampilkan data lama.
        if (state is! InboxLoaded) emit(InboxFailure(failure.message));
      },
      (items) => emit(InboxLoaded(items)),
    );
  }

  Future<void> markRead(String id) async {
    final current = state;
    if (current is! InboxLoaded) return;
    final target = current.items.where((n) => n.id == id).firstOrNull;
    if (target == null || target.isRead) return;

    emit(InboxLoaded([for (final n in current.items) n.id == id ? n.markedRead() : n]));
    await _markRead(id);
  }

  Future<void> markAllRead() async {
    final current = state;
    if (current is! InboxLoaded || current.unreadCount == 0) return;

    emit(InboxLoaded([for (final n in current.items) n.markedRead()]));
    await _markAllRead();
  }
}
