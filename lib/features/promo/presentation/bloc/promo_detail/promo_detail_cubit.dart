import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/promo/domain/entities/promo.dart';
import 'package:emas/features/promo/domain/usecases/promo_usecases.dart';

part 'promo_detail_state.dart';

/// Detail satu promo. Selalu mengambil dari API berdasarkan id agar halaman
/// juga bisa dibuka langsung lewat deep link `/promo/:id`.
@injectable
class PromoDetailCubit extends Cubit<PromoDetailState> {
  final GetPromoDetailUseCase _getPromoDetail;

  PromoDetailCubit(this._getPromoDetail) : super(const PromoDetailLoading());

  Future<void> load(String id) async {
    emit(const PromoDetailLoading());
    final result = await _getPromoDetail(id);
    if (isClosed) return;
    result.fold(
      (failure) => emit(PromoDetailFailure(failure.message)),
      (item) => emit(PromoDetailLoaded(item)),
    );
  }
}
