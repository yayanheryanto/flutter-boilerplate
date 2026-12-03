import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/promo/domain/entities/promo.dart';
import 'package:emas/features/promo/domain/usecases/promo_usecases.dart';

part 'promo_list_state.dart';

/// Daftar promo untuk carousel dashboard.
@injectable
class PromoListCubit extends Cubit<PromoListState> {
  final GetPromosUseCase _getPromos;

  PromoListCubit(this._getPromos) : super(const PromoListLoading());

  /// Muat (atau muat ulang) daftar.
  Future<void> load() async {
    final current = state;
    // Saat pull-to-refresh, data lama tetap tampil (tanpa skeleton).
    if (current is PromoListLoaded) {
      emit(current.copyWith(isRefreshing: true));
    } else {
      emit(const PromoListLoading());
    }

    final result = await _getPromos();
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        current is PromoListLoaded
            // Gagal refresh → tetap tampilkan data lama.
            ? current.copyWith(isRefreshing: false)
            : PromoListFailure(failure.message),
      ),
      (items) => emit(PromoListLoaded(items)),
    );
  }
}
