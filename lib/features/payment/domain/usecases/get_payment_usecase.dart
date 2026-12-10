import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/payment/domain/entities/payment.dart';
import 'package:emas/features/payment/domain/entities/payment_instruction.dart';
import 'package:emas/features/payment/domain/repositories/payment_repository.dart';

/// Detail & status tagihan (untuk halaman Cara Pembayaran).
@injectable
class GetPaymentUseCase extends UseCase<Payment, String> {
  final PaymentRepository _repository;
  GetPaymentUseCase(this._repository);

  @override
  Future<Either<AppFailure, Payment>> call(String paymentId) => _repository.getPayment(paymentId);
}

/// Sandbox: tandai tagihan lunas (tombol "Simulasi Bayar" saat mock).
@injectable
class SimulatePaymentUseCase extends UseCase<Payment, String> {
  final PaymentRepository _repository;
  SimulatePaymentUseCase(this._repository);

  @override
  Future<Either<AppFailure, Payment>> call(String paymentId) => _repository.simulatePaid(paymentId);
}

/// Panduan bayar per metode pembayaran.
@injectable
class GetPaymentInstructionsUseCase extends UseCase<List<PaymentInstruction>, String> {
  final PaymentRepository _repository;
  GetPaymentInstructionsUseCase(this._repository);

  @override
  Future<Either<AppFailure, List<PaymentInstruction>>> call(String methodId) => _repository.getInstructions(methodId);
}
