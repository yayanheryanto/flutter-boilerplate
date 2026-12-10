part of 'buy_npl_cubit.dart';

class BuyNplState extends Equatable {
  final List<NplCartItem> items;

  const BuyNplState({this.items = const []});

  /// Total NPL [productId] di semua lokasi & jadwal (badge kartu).
  int quantityOf(String productId) =>
      items.where((i) => i.productId == productId).fold(0, (sum, i) => sum + i.quantity);

  /// Jumlah NPL [productId] pada jadwal [scheduleId]; 0 bila belum ada.
  int quantityAt(String productId, String scheduleId) =>
      items.where((i) => i.productId == productId && i.scheduleId == scheduleId).firstOrNull?.quantity ?? 0;

  /// Baris pertama [productId] di keranjang (pilihan awal sheet).
  NplCartItem? firstItemOf(String productId) => items.where((i) => i.productId == productId).firstOrNull;

  int get totalAmount => items.fold(0, (sum, i) => sum + i.subtotal);

  int get totalQuantity => items.fold(0, (sum, i) => sum + i.quantity);

  @override
  List<Object?> get props => [items];
}
