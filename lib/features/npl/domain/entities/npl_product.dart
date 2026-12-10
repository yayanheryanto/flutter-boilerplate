import 'package:equatable/equatable.dart';

/// Jenis NPL yang bisa dibeli (`GET /npl/products`), per jenis produk lelang.
class NplProduct extends Equatable {
  /// `MM4` mobil, `MM2` motor.
  final String productId;
  final String name;

  /// Harga (deposit) per NPL, Rupiah.
  final int price;

  /// Jumlah maksimum per pembelian.
  final int maxQuantity;

  const NplProduct({required this.productId, required this.name, required this.price, required this.maxQuantity});

  @override
  List<Object?> get props => [productId, name, price, maxQuantity];
}
