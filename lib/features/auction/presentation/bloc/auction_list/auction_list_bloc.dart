import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:emas/features/auction/domain/entities/auction_list_item.dart';
import 'package:emas/features/auction/domain/entities/auction_list_query.dart';
import 'package:emas/features/auction/domain/entities/auction_status.dart';
import 'package:emas/features/auction/domain/usecases/get_auction_list_usecase.dart';

export 'package:emas/features/auction/domain/entities/auction_list_query.dart' show AuctionListSort;

part 'auction_list_event.dart';
part 'auction_list_state.dart';

/// Daftar lelang (`GET /auctions`), [perPage] per halaman + infinite scroll.
/// Pencarian, urutan & filter harga dikirim ke server; tiap perubahan memuat
/// ulang dari halaman 1.
@injectable
class AuctionListBloc extends Bloc<AuctionListEvent, AuctionListState> {
  static const int perPage = 10;

  final GetAuctionListUseCase _getAuctionList;
  String? _productId;
  AuctionStatus? _status;

  /// Penanda permintaan halaman 1 terakhir; respons lama diabaikan.
  int _requestId = 0;

  AuctionListBloc(this._getAuctionList) : super(const AuctionListState()) {
    on<AuctionListStarted>(_onStarted);
    on<AuctionListRefreshed>(_onRefreshed);
    on<AuctionListNextPageRequested>(_onNextPage);
    on<AuctionListSearchChanged>(_onSearchChanged);
    on<AuctionListSortChanged>(_onSortChanged);
    on<AuctionListFilterChanged>(_onFilterChanged);
  }

  Future<void> _onStarted(AuctionListStarted event, Emitter<AuctionListState> emit) async {
    _productId = event.productId;
    _status = switch (event.status) {
      'live' => AuctionStatus.live,
      'upcoming' => AuctionStatus.upcoming,
      _ => null,
    };
    await _loadFirstPage(emit, state, showSkeleton: true);
  }

  /// Pull-to-refresh: data lama tetap tampil sampai data baru datang.
  Future<void> _onRefreshed(AuctionListRefreshed event, Emitter<AuctionListState> emit) =>
      _loadFirstPage(emit, state, showSkeleton: state.items.isEmpty);

  Future<void> _onSearchChanged(AuctionListSearchChanged event, Emitter<AuctionListState> emit) async {
    if (event.query.trim() == state.query.trim()) return;
    await _loadFirstPage(emit, state.copyWith(query: event.query), showSkeleton: true);
  }

  Future<void> _onSortChanged(AuctionListSortChanged event, Emitter<AuctionListState> emit) =>
      _loadFirstPage(emit, state.copyWith(sort: event.sort), showSkeleton: true);

  Future<void> _onFilterChanged(AuctionListFilterChanged event, Emitter<AuctionListState> emit) => _loadFirstPage(
        emit,
        state.copyWith(minimumPrice: event.minimumPrice, maximumPrice: event.maximumPrice),
        showSkeleton: true,
      );

  AuctionListParams _params(AuctionListState s, int page) => AuctionListParams(
        productId: _productId,
        page: page,
        perPage: perPage,
        query: s.query,
        sort: s.sort,
        minPrice: s.minimumPrice,
        maxPrice: s.maximumPrice,
        status: _status,
      );

  Future<void> _loadFirstPage(
    Emitter<AuctionListState> emit,
    AuctionListState base, {
    required bool showSkeleton,
  }) async {
    final requestId = ++_requestId;
    emit(
      showSkeleton
          ? base.copyWith(status: AuctionListStatus.loading, items: const [], errorMessage: null)
          : base.copyWith(isRefreshing: true),
    );

    final result = await _getAuctionList(_params(base, 1));
    if (requestId != _requestId) return; // sudah ada permintaan yang lebih baru

    result.fold(
      (failure) => emit(
        state.items.isNotEmpty && !showSkeleton
            // Gagal refresh → data lama tetap tampil.
            ? state.copyWith(isRefreshing: false)
            : state.copyWith(status: AuctionListStatus.failure, errorMessage: failure.message, isRefreshing: false),
      ),
      (page) => emit(
        state.copyWith(
          status: AuctionListStatus.loaded,
          items: page.items,
          page: page.page,
          hasMore: page.hasMore,
          isRefreshing: false,
          isLoadingMore: false,
          loadMoreFailed: false,
          errorMessage: null,
        ),
      ),
    );
  }

  Future<void> _onNextPage(AuctionListNextPageRequested event, Emitter<AuctionListState> emit) async {
    final current = state;
    if (current.status != AuctionListStatus.loaded ||
        !current.hasMore ||
        current.isLoadingMore ||
        current.isRefreshing) {
      return;
    }
    final requestId = _requestId;
    emit(current.copyWith(isLoadingMore: true, loadMoreFailed: false));

    final result = await _getAuctionList(_params(current, current.page + 1));
    // Halaman 1 dimuat ulang selama menunggu → hasil ini sudah tidak relevan.
    if (requestId != _requestId) return;

    result.fold(
      (_) => emit(state.copyWith(isLoadingMore: false, loadMoreFailed: true)),
      (page) => emit(
        state.copyWith(
          // Hindari duplikat bila data bergeser di antara dua permintaan.
          items: [...state.items, ...page.items.where((a) => state.items.every((b) => b.id != a.id))],
          page: page.page,
          hasMore: page.hasMore,
          isLoadingMore: false,
        ),
      ),
    );
  }
}
