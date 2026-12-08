part of 'join_auction_cubit.dart';

enum JoinAuctionStatus { loading, loaded, failure }

class JoinAuctionState extends Equatable {
  final AuctionCategory selectedCategory;
  final JoinAuctionStatus status;
  final List<AuctionListItem> auctions;
  final String? errorMessage;

  const JoinAuctionState({
    this.selectedCategory = AuctionCategory.mobil,
    this.status = JoinAuctionStatus.loading,
    this.auctions = const [],
    this.errorMessage,
  });

  /// Sedang Berlangsung, urut jam mulai.
  List<AuctionListItem> get live => _byStart(auctions.where((a) => a.status == AuctionStatus.live));

  /// Akan Datang, yang paling dekat di atas.
  List<AuctionListItem> get upcoming => _byStart(auctions.where((a) => a.status == AuctionStatus.upcoming));

  static List<AuctionListItem> _byStart(Iterable<AuctionListItem> items) {
    final list = items.toList();
    final far = DateTime(9999);
    list.sort((a, b) => (a.startAt ?? far).compareTo(b.startAt ?? far));
    return list;
  }

  JoinAuctionState copyWith({
    AuctionCategory? selectedCategory,
    JoinAuctionStatus? status,
    List<AuctionListItem>? auctions,
    Object? errorMessage = _unset,
  }) =>
      JoinAuctionState(
        selectedCategory: selectedCategory ?? this.selectedCategory,
        status: status ?? this.status,
        auctions: auctions ?? this.auctions,
        errorMessage: identical(errorMessage, _unset) ? this.errorMessage : errorMessage as String?,
      );

  static const _unset = Object();

  @override
  List<Object?> get props => [selectedCategory, status, auctions, errorMessage];
}
