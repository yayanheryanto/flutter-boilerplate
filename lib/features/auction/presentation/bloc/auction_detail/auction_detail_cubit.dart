import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'auction_detail_state.dart';

@injectable
class AuctionDetailCubit extends Cubit<AuctionDetailState> {
  AuctionDetailCubit() : super(const AuctionDetailState());

  /// Tandai detail siap ditampilkan (data masih statis).
  void start() => emit(state.copyWith(status: AuctionDetailStatus.loaded));
}
