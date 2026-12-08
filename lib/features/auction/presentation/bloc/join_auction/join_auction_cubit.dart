import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/auction/domain/entities/auction_item.dart';
import 'package:emas/features/auction/domain/entities/auction_list_item.dart';
import 'package:emas/features/auction/domain/entities/auction_list_query.dart';
import 'package:emas/features/auction/domain/entities/auction_status.dart';
import 'package:emas/features/auction/domain/usecases/get_auction_list_usecase.dart';

part 'join_auction_state.dart';

/// Halaman Ikut Lelang: kategori terpilih + dua section dari `GET /auctions`
/// (`status=live` & `status=upcoming`, masing-masing [perPage] item). Section
/// yang masih punya data lain menampilkan "Lihat Semua".
@injectable
class JoinAuctionCubit extends Cubit<JoinAuctionState> {
  final GetAuctionListUseCase _getAuctions;

  JoinAuctionCubit(this._getAuctions) : super(const JoinAuctionState());

  /// Kategori yang punya jadwal lelang → `product_id`.
  static const productIds = {
    AuctionCategory.mobil: 'MM4',
    AuctionCategory.motor: 'MM2',
  };

  /// Jumlah kartu per section.
  static const int perPage = 5;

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
    if (showSkeleton) emit(state.copyWith(status: JoinAuctionStatus.loading, live: const [], upcoming: const []));

    AuctionListParams params(AuctionStatus status) =>
        AuctionListParams(productId: productId, perPage: perPage, status: status);
    final (liveResult, upcomingResult) = await (
      _getAuctions(params(AuctionStatus.live)),
      _getAuctions(params(AuctionStatus.upcoming)),
    ).wait;
    if (isClosed || requestId != _requestId) return;

    final failure = liveResult.getLeft().toNullable() ?? upcomingResult.getLeft().toNullable();
    if (failure != null) {
      // Gagal refresh dengan data lama → tetap tampilkan data lama.
      if (!showSkeleton && state.status == JoinAuctionStatus.loaded) return;
      emit(state.copyWith(status: JoinAuctionStatus.failure, errorMessage: failure.message));
      return;
    }
    final live = liveResult.getRight().toNullable()!;
    final upcoming = upcomingResult.getRight().toNullable()!;
    emit(
      state.copyWith(
        status: JoinAuctionStatus.loaded,
        live: live.items,
        liveHasMore: live.hasMore,
        upcoming: upcoming.items,
        upcomingHasMore: upcoming.hasMore,
        errorMessage: null,
      ),
    );
  }
}
