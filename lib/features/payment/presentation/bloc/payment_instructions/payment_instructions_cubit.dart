import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/payment/domain/entities/payment_instruction.dart';
import 'package:emas/features/payment/domain/usecases/get_payment_usecase.dart';

part 'payment_instructions_state.dart';

/// Panduan bayar per metode (`GET /payment-methods/{method_id}/instructions`).
@injectable
class PaymentInstructionsCubit extends Cubit<PaymentInstructionsState> {
  final GetPaymentInstructionsUseCase _getInstructions;

  PaymentInstructionsCubit(this._getInstructions) : super(const PaymentInstructionsState());

  Future<void> load(String methodId) async {
    emit(const PaymentInstructionsState());
    final result = await _getInstructions(methodId);
    if (isClosed) return;
    emit(result.fold(
      (failure) => PaymentInstructionsState(status: PaymentInstructionsStatus.failure, errorMessage: failure.message),
      (items) => PaymentInstructionsState(status: PaymentInstructionsStatus.loaded, items: items),
    ));
  }
}
