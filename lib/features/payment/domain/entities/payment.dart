import 'package:equatable/equatable.dart';

enum PaymentStatus {
  pending,
  paid,
  expired;

  static PaymentStatus fromApi(String? value) =>
      PaymentStatus.values.where((s) => s.name == value).firstOrNull ?? PaymentStatus.pending;
}

/// Tagihan virtual account (`GET /payments/{payment_id}`).
class Payment extends Equatable {
  final String paymentId;
  final PaymentStatus status;
  final String methodId;
  final String methodName;
  final String bankName;
  final String vaNumber;
  final int amount;
  final DateTime expiredAt;
  final DateTime? paidAt;

  const Payment({
    required this.paymentId,
    required this.status,
    required this.methodId,
    required this.methodName,
    required this.bankName,
    required this.vaNumber,
    required this.amount,
    required this.expiredAt,
    this.paidAt,
  });

  bool get isPaid => status == PaymentStatus.paid;
  bool get isExpired => status == PaymentStatus.expired;

  @override
  List<Object?> get props => [paymentId, status, methodId, methodName, bankName, vaNumber, amount, expiredAt, paidAt];
}
