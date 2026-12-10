import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/npl/domain/entities/npl_order.dart';
import 'package:emas/features/npl/domain/usecases/npl_order_usecases.dart';

part 'npl_order_state.dart';

/// Detail pesanan NPL (`GET /npl/orders/{order_id}`) untuk halaman berhasil.
@injectable
class NplOrderCubit extends Cubit<NplOrderState> {
  final GetNplOrderUseCase _getOrder;

  NplOrderCubit(this._getOrder) : super(const NplOrderState());

  Future<void> load(String orderId) async {
    emit(const NplOrderState());
    final result = await _getOrder(orderId);
    if (isClosed) return;
    emit(result.fold(
      (failure) => NplOrderState(status: NplOrderStatus.failure, errorMessage: failure.message),
      (order) => NplOrderState(status: NplOrderStatus.loaded, order: order),
    ));
  }
}
