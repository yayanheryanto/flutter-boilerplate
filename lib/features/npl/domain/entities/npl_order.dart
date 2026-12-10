import 'package:equatable/equatable.dart';

/// NPL yang diterbitkan setelah pembayaran.
class PurchasedNpl extends Equatable {
  final String nplNumber;
  final String productId;
  final String branchName;
  final DateTime scheduleStartAt;

  const PurchasedNpl({
    required this.nplNumber,
    required this.productId,
    required this.branchName,
    required this.scheduleStartAt,
  });

  @override
  List<Object?> get props => [nplNumber, productId, branchName, scheduleStartAt];
}

/// Hasil `POST /npl/orders`.
class NplOrder extends Equatable {
  final String orderId;

  /// `paid` / `pending`.
  final String status;
  final int totalAmount;
  final String paymentMethodName;
  final DateTime? paidAt;
  final List<PurchasedNpl> npls;

  const NplOrder({
    required this.orderId,
    required this.status,
    required this.totalAmount,
    required this.paymentMethodName,
    required this.paidAt,
    required this.npls,
  });

  bool get isPaid => status == 'paid';

  @override
  List<Object?> get props => [orderId, status, totalAmount, paymentMethodName, paidAt, npls];
}
