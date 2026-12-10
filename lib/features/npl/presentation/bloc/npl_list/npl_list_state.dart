part of 'npl_list_cubit.dart';

enum NplListStatus { loading, loaded, failure }

class NplListState<T> extends Equatable {
  final NplListStatus status;
  final List<T> items;

  /// Halaman terakhir yang sudah dimuat.
  final int page;
  final bool hasMore;
  final bool isLoadingMore;

  /// Memuat halaman berikutnya gagal → "Coba lagi" di bawah daftar.
  final bool loadMoreFailed;
  final String? errorMessage;

  const NplListState({
    this.status = NplListStatus.loading,
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
    this.errorMessage,
  });

  NplListState<T> copyWith({
    List<T>? items,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) =>
      NplListState<T>(
        status: status,
        items: items ?? this.items,
        page: page ?? this.page,
        hasMore: hasMore ?? this.hasMore,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [status, items, page, hasMore, isLoadingMore, loadMoreFailed, errorMessage];
}
