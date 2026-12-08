part of 'join_auction_cubit.dart';

enum JoinAuctionStatus { loading, loaded, failure }

class JoinAuctionState extends Equatable {
  final AuctionCategory selectedCategory;
  final JoinAuctionStatus status;

  /// Sedang Berlangsung (maks. `perPage`, urut jadwal dari server).
  final List<AuctionListItem> live;
  final bool liveHasMore;

  /// Akan Datang (maks. `perPage`, yang paling dekat di atas).
  final List<AuctionListItem> upcoming;
  final bool upcomingHasMore;
  final String? errorMessage;

  const JoinAuctionState({
    this.selectedCategory = AuctionCategory.mobil,
    this.status = JoinAuctionStatus.loading,
    this.live = const [],
    this.liveHasMore = false,
    this.upcoming = const [],
    this.upcomingHasMore = false,
    this.errorMessage,
  });

  JoinAuctionState copyWith({
    AuctionCategory? selectedCategory,
    JoinAuctionStatus? status,
    List<AuctionListItem>? live,
    bool? liveHasMore,
    List<AuctionListItem>? upcoming,
    bool? upcomingHasMore,
    Object? errorMessage = _unset,
  }) =>
      JoinAuctionState(
        selectedCategory: selectedCategory ?? this.selectedCategory,
        status: status ?? this.status,
        live: live ?? this.live,
        liveHasMore: liveHasMore ?? this.liveHasMore,
        upcoming: upcoming ?? this.upcoming,
        upcomingHasMore: upcomingHasMore ?? this.upcomingHasMore,
        errorMessage: identical(errorMessage, _unset) ? this.errorMessage : errorMessage as String?,
      );

  static const _unset = Object();

  @override
  List<Object?> get props =>
      [selectedCategory, status, live, liveHasMore, upcoming, upcomingHasMore, errorMessage];
}
