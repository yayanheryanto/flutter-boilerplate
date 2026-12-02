import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/inbox/domain/usecases/inbox_usecases.dart';

/// Jumlah notifikasi belum dibaca untuk badge lonceng (state = jumlah).
///
/// Disediakan global di `App` agar halaman Notifikasi bisa memperbarui badge
/// saat item ditandai dibaca.
@injectable
class InboxUnreadCubit extends Cubit<int> {
  final GetUnreadNotificationCountUseCase _getUnreadCount;

  InboxUnreadCubit(this._getUnreadCount) : super(0);

  /// Ambil jumlah terbaru dari server; gagal → jumlah lama dipertahankan.
  Future<void> refresh() async {
    final result = await _getUnreadCount();
    if (isClosed) return;
    result.fold((_) {}, emit);
  }

  /// Set langsung (mis. dari halaman Notifikasi setelah tandai dibaca).
  void setCount(int count) => emit(count < 0 ? 0 : count);
}
