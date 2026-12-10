import 'package:equatable/equatable.dart';

/// Satu baris keranjang Beli NPL: [quantity] NPL [productId] untuk lelang di
/// cabang [branchCode] pada jadwal [scheduleId].
class NplCartItem extends Equatable {
  final String productId;
  final String productName;
  final String branchCode;
  final String branchName;
  final String scheduleId;
  final DateTime scheduleStartAt;
  final int price;
  final int quantity;

  const NplCartItem({
    required this.productId,
    required this.productName,
    required this.branchCode,
    required this.branchName,
    required this.scheduleId,
    required this.scheduleStartAt,
    required this.price,
    required this.quantity,
  });

  int get subtotal => price * quantity;

  /// Kunci baris (jenis + jadwal; jadwal sudah unik per cabang).
  String get key => '$productId|$scheduleId';

  @override
  List<Object?> get props =>
      [productId, productName, branchCode, branchName, scheduleId, scheduleStartAt, price, quantity];
}
