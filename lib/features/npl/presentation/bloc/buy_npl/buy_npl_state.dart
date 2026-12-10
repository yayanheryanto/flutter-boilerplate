part of 'buy_npl_cubit.dart';

/// Satu baris keranjang: [quantity] NPL [productId] untuk lelang di [branch].
class NplCartItem extends Equatable {
  final String productId;
  final NplBranch branch;
  final int price;
  final int quantity;

  const NplCartItem({required this.productId, required this.branch, required this.price, required this.quantity});

  int get subtotal => price * quantity;

  @override
  List<Object?> get props => [productId, branch, price, quantity];
}

class BuyNplState extends Equatable {
  final List<NplCartItem> items;

  const BuyNplState({this.items = const []});

  /// Total NPL [productId] di semua lokasi (badge kartu).
  int quantityOf(String productId) =>
      items.where((i) => i.productId == productId).fold(0, (sum, i) => sum + i.quantity);

  /// Jumlah NPL [productId] di cabang [branchCode]; 0 bila belum ada.
  int quantityAt(String productId, String branchCode) =>
      items.where((i) => i.productId == productId && i.branch.code == branchCode).firstOrNull?.quantity ?? 0;

  /// Lokasi pertama [productId] yang sudah ada di keranjang (pilihan awal sheet).
  NplBranch? firstBranchOf(String productId) => items.where((i) => i.productId == productId).firstOrNull?.branch;

  int get totalAmount => items.fold(0, (sum, i) => sum + i.subtotal);

  int get totalQuantity => items.fold(0, (sum, i) => sum + i.quantity);

  @override
  List<Object?> get props => [items];
}
