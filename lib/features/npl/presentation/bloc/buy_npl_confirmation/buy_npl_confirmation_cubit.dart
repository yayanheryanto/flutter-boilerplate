import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/npl/domain/entities/npl_cart_item.dart';
import 'package:emas/features/npl/domain/entities/npl_order.dart';
import 'package:emas/features/npl/domain/usecases/npl_order_usecases.dart';
import 'package:emas/features/payment/domain/entities/payment_method.dart';

part 'buy_npl_confirmation_state.dart';

/// Pembayaran NPL: metode pembayaran (`GET /payment-methods`), persetujuan
/// syarat & ketentuan, lalu buat pesanan + tagihan VA (`POST /npl/orders`).
@injectable
class BuyNplConfirmationCubit extends Cubit<BuyNplConfirmationState> {
  final GetPaymentMethodsUseCase _getMethods;
  final CreateNplOrderUseCase _createOrder;

  BuyNplConfirmationCubit(this._getMethods, this._createOrder) : super(const BuyNplConfirmationState());

  Future<void> loadMethods() async {
    emit(state.copyWith(methodsStatus: MethodsStatus.loading));
    final result = await _getMethods();
    if (isClosed) return;
    emit(result.fold(
      (_) => state.copyWith(methodsStatus: MethodsStatus.failure),
      (methods) => state.copyWith(methodsStatus: MethodsStatus.loaded, methods: methods),
    ));
  }

  void selectPaymentMethod(PaymentMethod method) => emit(state.copyWith(selectedMethod: method));

  void setAgreeToTerms(bool value) => emit(state.copyWith(agreeToTerms: value));

  Future<void> pay(List<NplCartItem> items) async {
    final method = state.selectedMethod;
    if (!state.canPay || method == null) return;
    emit(state.copyWith(isPaying: true));
    final result = await _createOrder((items: items, paymentMethodId: method.id));
    if (isClosed) return;
    emit(result.fold(
      (failure) => state.copyWith(isPaying: false, errorMessage: failure.message, errorId: state.errorId + 1),
      (order) => state.copyWith(isPaying: false, order: order),
    ));
  }
}
