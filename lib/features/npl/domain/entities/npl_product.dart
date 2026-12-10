import 'package:equatable/equatable.dart';

/// Cabang lokasi lelang tempat NPL berlaku.
class NplBranch extends Equatable {
  final String code;
  final String name;

  const NplBranch({required this.code, required this.name});

  @override
  List<Object?> get props => [code, name];
}

/// Info pembelian NPL satu jenis produk (`GET /npl/products/{product_id}`):
/// harga, batas jumlah, dan lokasi lelang yang bisa dipilih.
class NplProduct extends Equatable {
  /// `MM4` mobil, `MM2` motor.
  final String productId;

  /// Harga (deposit) per NPL, Rupiah.
  final int price;

  /// Jumlah maksimum per lokasi per pembelian.
  final int maxQuantity;
  final List<NplBranch> branches;

  const NplProduct({
    required this.productId,
    required this.price,
    required this.maxQuantity,
    required this.branches,
  });

  @override
  List<Object?> get props => [productId, price, maxQuantity, branches];
}
