import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/inbox/domain/entities/inbox_notification.dart';
import 'package:emas/features/inbox/domain/usecases/inbox_usecases.dart';

part 'inbox_detail_state.dart';

/// Detail satu notifikasi (`/notifications/:id`). Membuka detail sekaligus
/// menandai notifikasi dibaca.
@injectable
class InboxDetailCubit extends Cubit<InboxDetailState> {
  final GetNotificationDetailUseCase _getDetail;
  final MarkNotificationReadUseCase _markRead;

  InboxDetailCubit(this._getDetail, this._markRead) : super(const InboxDetailLoading());

  Future<void> load(String id) async {
    emit(const InboxDetailLoading());
    final result = await _getDetail(id);
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(InboxDetailFailure(failure.message)),
      (item) async {
        emit(InboxDetailLoaded(item.markedRead()));
        if (!item.isRead) await _markRead(id);
      },
    );
  }
}
