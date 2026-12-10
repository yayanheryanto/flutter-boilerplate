import 'package:fpdart/fpdart.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/payment/domain/entities/payment.dart';

abstract class PaymentRepository {
  /// `GET /payments/{payment_id}` — nomor VA, nominal, batas waktu & status.
  Future<Either<AppFailure, Payment>> getPayment(String paymentId);
}
