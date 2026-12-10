part of 'payment_instructions_cubit.dart';

enum PaymentInstructionsStatus { loading, loaded, failure }

class PaymentInstructionsState extends Equatable {
  final PaymentInstructionsStatus status;
  final List<PaymentInstruction> items;
  final String? errorMessage;

  const PaymentInstructionsState({
    this.status = PaymentInstructionsStatus.loading,
    this.items = const [],
    this.errorMessage,
  });

  @override
  List<Object?> get props => [status, items, errorMessage];
}
