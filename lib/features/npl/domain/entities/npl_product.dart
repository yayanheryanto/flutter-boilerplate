import 'package:equatable/equatable.dart';

/// Jadwal lelang di satu cabang.
class NplSchedule extends Equatable {
  final String id;
  final DateTime startAt;

  const NplSchedule({required this.id, required this.startAt});

  @override
  List<Object?> get props => [id, startAt];
}

/// Cabang lokasi lelang tempat NPL berlaku, beserta jadwal lelangnya.
class NplBranch extends Equatable {
  final String code;
  final String name;
  final List<NplSchedule> schedules;

  const NplBranch({required this.code, required this.name, this.schedules = const []});

  @override
  List<Object?> get props => [code, name, schedules];
}

/// Info pembelian NPL satu jenis produk (`GET /npl/products/{product_id}`):
/// harga, batas jumlah, lokasi & jadwal lelang yang bisa dipilih.
class NplProduct extends Equatable {
  /// `MM4` mobil, `MM2` motor.
  final String productId;

  /// Harga (deposit) per NPL, Rupiah.
  final int price;

  /// Jumlah maksimum per jadwal per pembelian.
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
