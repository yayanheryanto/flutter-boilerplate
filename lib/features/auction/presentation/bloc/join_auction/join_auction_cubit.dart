import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:emas/features/auction/domain/entities/auction_item.dart';

part 'join_auction_state.dart';

@injectable
class JoinAuctionCubit extends Cubit<JoinAuctionState> {
  JoinAuctionCubit() : super(const JoinAuctionState());

  void selectCategory(AuctionCategory category) => emit(state.copyWith(selectedCategory: category));
}
