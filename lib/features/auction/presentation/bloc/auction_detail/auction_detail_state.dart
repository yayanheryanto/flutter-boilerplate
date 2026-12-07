part of 'auction_detail_cubit.dart';

sealed class AuctionDetailState extends Equatable {
  const AuctionDetailState();

  @override
  List<Object?> get props => [];
}

class AuctionDetailLoading extends AuctionDetailState {
  const AuctionDetailLoading();
}

class AuctionDetailLoaded extends AuctionDetailState {
  final AuctionDetail detail;

  const AuctionDetailLoaded(this.detail);

  @override
  List<Object?> get props => [detail];
}

class AuctionDetailFailure extends AuctionDetailState {
  final String message;

  const AuctionDetailFailure(this.message);

  @override
  List<Object?> get props => [message];
}
