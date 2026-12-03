import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:emas/features/payment/domain/entities/payment_method.dart';

part 'buy_npl_confirmation_state.dart';

@injectable
class BuyNplConfirmationCubit extends Cubit<BuyNplConfirmationState> {
  BuyNplConfirmationCubit() : super(const BuyNplConfirmationState());

  void selectPaymentMethod(PaymentMethod method) => emit(state.copyWith(selectedMethod: method));

  void setAgreeToTerms(bool value) => emit(state.copyWith(agreeToTerms: value));
}
