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

  /// Muat ulang tanpa skeleton (mis. kembali dari live auction); gagal →
  /// data lama dipertahankan.
  Future<void> refresh(String auctionId) async {
    final result = await _getDetail(auctionId);
    if (isClosed) return;
    result.fold((_) {}, (detail) => emit(AuctionDetailLoaded(detail)));
  }

  Future<void> load(String auctionId) async {
    emit(const AuctionDetailLoading());
    final result = await _getDetail(auctionId);
    if (isClosed) return;
    emit(result.fold(
      (failure) => AuctionDetailFailure(failure.message),
      AuctionDetailLoaded.new,
    ));
  }
}
