import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/auction/domain/entities/auction_detail.dart';
import 'package:emas/features/auction/domain/usecases/get_auction_detail_usecase.dart';

part 'auction_detail_state.dart';

@injectable
class AuctionDetailCubit extends Cubit<AuctionDetailState> {
  final GetAuctionDetailUseCase _getDetail;

  AuctionDetailCubit(this._getDetail) : super(const AuctionDetailLoading());

  Future<void> load(String auctionId) async {
    emit(const AuctionDetailLoading());
    final result = await _getDetail(auctionId);
    if (isClosed) return;
    emit(result.fold(
      (failure) => AuctionDetailFailure(failure.message),
      AuctionDetailLoaded.new,
    ));
  }

  /// Muat ulang tanpa skeleton (mis. kembali dari live auction agar status
  /// & `my_participation` terbaru); gagal → data lama tetap tampil.
  Future<void> refresh(String auctionId) async {
    final result = await _getDetail(auctionId);
    if (isClosed) return;
    result.fold((_) {}, (detail) => emit(AuctionDetailLoaded(detail)));
  }
}
