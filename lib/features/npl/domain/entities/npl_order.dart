import 'package:equatable/equatable.dart';

/// NPL yang diterbitkan setelah pembayaran.
class PurchasedNpl extends Equatable {
  final String nplNumber;
  final String productId;
  final String productName;
  final String branchName;
  final DateTime scheduleStartAt;

  const PurchasedNpl({
    required this.nplNumber,
    required this.productId,
    required this.productName,
    required this.branchName,
    required this.scheduleStartAt,
  });

  @override
  List<Object?> get props => [nplNumber, productId, productName, branchName, scheduleStartAt];
}

/// Satu baris pesanan: jenis + cabang + jadwal + jumlah.
class NplOrderItem extends Equatable {
  final String productId;
  final String productName;
  final String branchName;
  final DateTime scheduleStartAt;
  final int quantity;
  final int price;

  const NplOrderItem({
    required this.productId,
    required this.productName,
    required this.branchName,
    required this.scheduleStartAt,
    required this.quantity,
    required this.price,
  });

  int get subtotal => price * quantity;

  @override
  List<Object?> get props => [productId, productName, branchName, scheduleStartAt, quantity, price];
}

/// Pesanan NPL (`POST /npl/orders`, `GET /npl/orders`, `GET /npl/orders/{order_id}`).
class NplOrder extends Equatable {
  final String orderId;

  /// Tagihan VA-nya (`GET /payments/{payment_id}`).
  final String paymentId;

  /// `pending` / `paid` / `expired`.
  final String status;
  final int totalAmount;
  final String paymentMethodName;

  /// Batas bayar tagihan.
  final DateTime? expiredAt;
  final DateTime? paidAt;
  final List<NplOrderItem> items;

  /// Nomor NPL — baru terisi setelah `paid`.
  final List<PurchasedNpl> npls;

  const NplOrder({
    required this.orderId,
    required this.paymentId,
    required this.status,
    required this.totalAmount,
    required this.paymentMethodName,
    this.expiredAt,
    required this.paidAt,
    this.items = const [],
    required this.npls,
  });

  bool get isPaid => status == 'paid';

  int get totalQuantity => items.fold(0, (sum, i) => sum + i.quantity);

  @override
  List<Object?> get props =>
      [orderId, paymentId, status, totalAmount, paymentMethodName, expiredAt, paidAt, items, npls];
}

/// Satu halaman daftar (`items` + `pagination`).
class NplPage<T> extends Equatable {
  final List<T> items;
  final int page;
  final bool hasMore;

  const NplPage({required this.items, required this.page, required this.hasMore});

  @override
  List<Object?> get props => [items, page, hasMore];
}
