import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/auction/domain/entities/auction_item.dart';
import 'package:emas/features/auction/domain/entities/auction_list_item.dart';
import 'package:emas/features/auction/domain/entities/auction_list_query.dart';
import 'package:emas/features/auction/domain/entities/auction_status.dart';
import 'package:emas/features/auction/domain/usecases/get_auction_list_usecase.dart';

part 'join_auction_state.dart';

/// Halaman Ikut Lelang: kategori terpilih + lelangnya (`GET /auctions?product_id=`,
/// sama dengan daftar dari dashboard), dipisah Sedang Berlangsung / Akan Datang.
@injectable
class JoinAuctionCubit extends Cubit<JoinAuctionState> {
  final GetAuctionListUseCase _getAuctions;

  JoinAuctionCubit(this._getAuctions) : super(const JoinAuctionState());

  /// Kategori yang punya jadwal lelang → `product_id`.
  static const productIds = {
    AuctionCategory.mobil: 'MM4',
    AuctionCategory.motor: 'MM2',
  };

  /// Batas maksimum `per_page` server.
  static const int perPageAll = 50;

  /// Penanda permintaan terakhir; respons lama (ganti kategori cepat) diabaikan.
  int _requestId = 0;

  Future<void> load() => _fetch(state.selectedCategory, showSkeleton: true);

  /// Tarik-untuk-segarkan: data lama tetap tampil sampai yang baru datang.
  Future<void> refresh() => _fetch(state.selectedCategory, showSkeleton: false);

  Future<void> selectCategory(AuctionCategory category) async {
    if (category == state.selectedCategory || !productIds.containsKey(category)) return;
    emit(state.copyWith(selectedCategory: category));
    await _fetch(category, showSkeleton: true);
  }

  Future<void> _fetch(AuctionCategory category, {required bool showSkeleton}) async {
    final productId = productIds[category];
    if (productId == null) return;
    final requestId = ++_requestId;
    if (showSkeleton) emit(state.copyWith(status: JoinAuctionStatus.loading, auctions: const []));

    // Satu halaman besar: section Berlangsung / Akan Datang dibagi di aplikasi.
    final result = await _getAuctions(AuctionListParams(productId: productId, perPage: perPageAll));
    if (isClosed || requestId != _requestId) return;
    emit(result.fold(
      (failure) => state.copyWith(status: JoinAuctionStatus.failure, errorMessage: failure.message),
      (page) => state.copyWith(status: JoinAuctionStatus.loaded, auctions: page.items, errorMessage: null),
    ));
  }
}
