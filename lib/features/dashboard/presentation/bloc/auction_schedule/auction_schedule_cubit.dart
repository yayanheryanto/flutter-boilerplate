import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/auction/domain/entities/auction_list_item.dart';
import 'package:emas/features/auction/domain/usecases/get_auction_schedule_usecase.dart';

part 'auction_schedule_state.dart';

/// Bagian "Jadwal Lelang" di Beranda: [limit] lelang terdekat (berlangsung /
/// akan datang) dari semua kategori.
@injectable
class AuctionScheduleCubit extends Cubit<AuctionScheduleState> {
  /// Jumlah kartu di dashboard.
  static const int limit = 5;

  final GetAuctionScheduleUseCase _getSchedule;

  AuctionScheduleCubit(this._getSchedule) : super(const AuctionScheduleState());

  /// Skeleton hanya saat belum ada data (refresh tetap menampilkan data lama).
  Future<void> load() async {
    if (state.auctions.isEmpty) emit(state.copyWith(status: AuctionScheduleStatus.loading));
    final result = await _getSchedule(limit);
    if (isClosed) return;
    emit(result.fold(
      (failure) => state.auctions.isEmpty
          ? state.copyWith(status: AuctionScheduleStatus.failure, errorMessage: failure.message)
          : state.copyWith(status: AuctionScheduleStatus.loaded),
      (auctions) => AuctionScheduleState(status: AuctionScheduleStatus.loaded, auctions: auctions),
    ));
  }
}
