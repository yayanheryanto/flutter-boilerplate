import 'package:fpdart/fpdart.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/payment/domain/entities/payment.dart';
import 'package:emas/features/payment/domain/entities/payment_instruction.dart';

abstract class PaymentRepository {
  /// `GET /payments/{payment_id}` — nomor VA, nominal, batas waktu & status.
  Future<Either<AppFailure, Payment>> getPayment(String paymentId);

  /// `GET /payment-methods/{method_id}/instructions` — panduan bayar per kanal.
  Future<Either<AppFailure, List<PaymentInstruction>>> getInstructions(String methodId);

  /// `POST /payments/{payment_id}/simulate-paid` — **sandbox saja**: tandai
  /// tagihan lunas untuk mencoba alur tanpa transfer sungguhan.
  Future<Either<AppFailure, Payment>> simulatePaid(String paymentId);
}
