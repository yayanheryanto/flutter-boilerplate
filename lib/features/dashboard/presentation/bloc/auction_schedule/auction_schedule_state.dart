part of 'auction_schedule_cubit.dart';

enum AuctionScheduleStatus { loading, loaded, failure }

class AuctionScheduleState extends Equatable {
  final AuctionScheduleStatus status;
  final List<AuctionListItem> auctions;
  final String? errorMessage;

  const AuctionScheduleState({
    this.status = AuctionScheduleStatus.loading,
    this.auctions = const [],
    this.errorMessage,
  });

  AuctionScheduleState copyWith({
    AuctionScheduleStatus? status,
    List<AuctionListItem>? auctions,
    String? errorMessage,
  }) =>
      AuctionScheduleState(
        status: status ?? this.status,
        auctions: auctions ?? this.auctions,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [status, auctions, errorMessage];
}
