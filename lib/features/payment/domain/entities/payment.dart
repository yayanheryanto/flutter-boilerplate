import 'package:equatable/equatable.dart';

import 'package:emas/features/payment/domain/entities/payment_instruction.dart';

enum PaymentStatus {
  pending,
  paid,
  expired;

  static PaymentStatus fromApi(String? value) =>
      PaymentStatus.values.where((s) => s.name == value).firstOrNull ?? PaymentStatus.pending;
}

/// Jenis yang ditagih oleh sebuah payment.
enum PaymentReferenceType {
  /// Pembelian NPL (`id` = `order_id`).
  nplOrder('npl_order'),

  /// Pelunasan lelang yang dimenangkan (belum ada alurnya).
  auctionSettlement('auction_settlement'),

  unknown('unknown');

  final String apiValue;
  const PaymentReferenceType(this.apiValue);

  static PaymentReferenceType fromApi(String? value) =>
      PaymentReferenceType.values.where((t) => t.apiValue == value).firstOrNull ?? PaymentReferenceType.unknown;
}

/// Pemilik tagihan — dipakai untuk menentukan halaman setelah lunas.
class PaymentReference extends Equatable {
  final PaymentReferenceType type;
  final String id;

  const PaymentReference({required this.type, required this.id});

  @override
  List<Object?> get props => [type, id];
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
  final PaymentReference reference;

  /// Panduan bayar per kanal (ATM, mobile banking, …) untuk metode tagihan ini.
  final List<PaymentInstruction> instructions;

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
    required this.reference,
    this.instructions = const [],
  });

  bool get isPaid => status == PaymentStatus.paid;
  bool get isExpired => status == PaymentStatus.expired;

  @override
  List<Object?> get props => [paymentId, status, methodId, methodName, bankName, vaNumber, amount, expiredAt, paidAt, reference, instructions];
}
