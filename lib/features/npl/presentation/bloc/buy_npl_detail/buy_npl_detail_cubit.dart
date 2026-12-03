import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'buy_npl_detail_state.dart';

@injectable
class BuyNplDetailCubit extends Cubit<BuyNplDetailState> {
  BuyNplDetailCubit() : super(const BuyNplDetailState());

  /// Tandai detail siap ditampilkan (data masih statis).
  void start() => emit(state.copyWith(status: BuyNplDetailStatus.loaded));
}
