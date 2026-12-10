import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/npl/domain/entities/npl_order.dart';
import 'package:emas/features/npl/domain/usecases/npl_order_usecases.dart';

part 'npl_list_state.dart';

/// Daftar berhalaman ([perPage]) + infinite scroll + pull-to-refresh untuk
/// tab NPL. Turunannya: [NplBillsCubit] (Tagihan) & [ActiveNplsCubit] (NPL Aktif).
abstract class NplListCubit<T> extends Cubit<NplListState<T>> {
  static const int perPage = 10;

  /// Penanda muat halaman 1 terakhir; hasil halaman lama diabaikan.
  int _generation = 0;

  NplListCubit() : super(NplListState<T>());

  Future<Either<AppFailure, NplPage<T>>> fetch(int page);

  /// Id unik item untuk membuang duplikat antarhalaman.
  String keyOf(T item);

  /// Muat awal (skeleton) atau refresh (data lama tetap tampil), dari halaman 1.
  Future<void> load() async {
    final generation = ++_generation;
    if (state.status != NplListStatus.loaded) emit(NplListState<T>());
    final result = await fetch(1);
    if (isClosed || generation != _generation) return;
    result.fold(
      (failure) {
        if (state.status != NplListStatus.loaded) {
          emit(NplListState<T>(status: NplListStatus.failure, errorMessage: failure.message));
        }
      },
      (page) => emit(NplListState<T>(
        status: NplListStatus.loaded,
        items: page.items,
        page: page.page,
        hasMore: page.hasMore,
      )),
    );
  }

  Future<void> loadMore() async {
    final current = state;
    if (current.status != NplListStatus.loaded || !current.hasMore || current.isLoadingMore) return;
    final generation = _generation;
    emit(current.copyWith(isLoadingMore: true, loadMoreFailed: false));

    final result = await fetch(current.page + 1);
    final latest = state;
    if (isClosed || generation != _generation) return;
    result.fold(
      (_) => emit(latest.copyWith(isLoadingMore: false, loadMoreFailed: true)),
      (page) {
        final keys = latest.items.map(keyOf).toSet();
        emit(latest.copyWith(
          items: [...latest.items, ...page.items.where((i) => !keys.contains(keyOf(i)))],
          page: page.page,
          hasMore: page.hasMore,
          isLoadingMore: false,
        ));
      },
    );
  }
}

/// Tab Tagihan: pesanan NPL `pending`.
@injectable
class NplBillsCubit extends NplListCubit<NplOrder> {
  final GetNplBillsUseCase _getBills;

  NplBillsCubit(this._getBills);

  @override
  Future<Either<AppFailure, NplPage<NplOrder>>> fetch(int page) =>
      _getBills((page: page, perPage: NplListCubit.perPage));

  @override
  String keyOf(NplOrder item) => item.orderId;
}

/// Tab NPL Aktif: nomor NPL yang sudah lunas & jadwalnya belum lewat.
@injectable
class ActiveNplsCubit extends NplListCubit<PurchasedNpl> {
  final GetActiveNplsUseCase _getNpls;

  ActiveNplsCubit(this._getNpls);

  @override
  Future<Either<AppFailure, NplPage<PurchasedNpl>>> fetch(int page) =>
      _getNpls((page: page, perPage: NplListCubit.perPage));

  @override
  String keyOf(PurchasedNpl item) => item.nplNumber;
}
