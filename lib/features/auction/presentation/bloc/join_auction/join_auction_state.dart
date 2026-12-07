part of 'join_auction_cubit.dart';

enum JoinAuctionStatus { loading, loaded, failure }

class JoinAuctionState extends Equatable {
  final AuctionCategory selectedCategory;
  final JoinAuctionStatus status;
  final List<AuctionSession> sessions;
  final String? errorMessage;

  const JoinAuctionState({
    this.selectedCategory = AuctionCategory.mobil,
    this.status = JoinAuctionStatus.loading,
    this.sessions = const [],
    this.errorMessage,
  });

  List<AuctionSession> get live => sessions.where((s) => s.isLive).toList(growable: false);
  List<AuctionSession> get upcoming => sessions.where((s) => !s.isLive).toList(growable: false);

  JoinAuctionState copyWith({
    AuctionCategory? selectedCategory,
    JoinAuctionStatus? status,
    List<AuctionSession>? sessions,
    Object? errorMessage = _unset,
  }) =>
      JoinAuctionState(
        selectedCategory: selectedCategory ?? this.selectedCategory,
        status: status ?? this.status,
        sessions: sessions ?? this.sessions,
        errorMessage: identical(errorMessage, _unset) ? this.errorMessage : errorMessage as String?,
      );

  static const _unset = Object();

  @override
  List<Object?> get props => [selectedCategory, status, sessions, errorMessage];
}
