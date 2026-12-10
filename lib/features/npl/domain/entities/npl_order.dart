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

/// Pesanan NPL (`POST /npl/orders`, `GET /npl/orders/{order_id}`).
class NplOrder extends Equatable {
  final String orderId;

  /// Tagihan VA-nya (`GET /payments/{payment_id}`).
  final String paymentId;

  /// `pending` / `paid` / `expired`.
  final String status;
  final int totalAmount;
  final String paymentMethodName;
  final DateTime? paidAt;

  /// Nomor NPL — baru terisi setelah `paid`.
  final List<PurchasedNpl> npls;

  const NplOrder({
    required this.orderId,
    required this.paymentId,
    required this.status,
    required this.totalAmount,
    required this.paymentMethodName,
    required this.paidAt,
    required this.npls,
  });

  bool get isPaid => status == 'paid';

  @override
  List<Object?> get props => [orderId, paymentId, status, totalAmount, paymentMethodName, paidAt, npls];
}
