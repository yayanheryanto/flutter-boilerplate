part of 'buy_npl_cubit.dart';

enum BuyNplStatus { loading, loaded, failure }

class BuyNplState extends Equatable {
  final BuyNplStatus status;
  final List<NplProduct> products;

  /// Jumlah NPL per `product_id` yang akan dibeli.
  final Map<String, int> cart;
  final String? errorMessage;

  const BuyNplState({
    this.status = BuyNplStatus.loading,
    this.products = const [],
    this.cart = const {},
    this.errorMessage,
  });

  int quantityOf(String productId) => cart[productId] ?? 0;

  /// Total tagihan seluruh NPL di keranjang.
  int get totalAmount =>
      products.fold(0, (sum, p) => sum + p.price * quantityOf(p.productId));

  int get totalQuantity => cart.values.fold(0, (sum, q) => sum + q);

  BuyNplState copyWith({
    BuyNplStatus? status,
    List<NplProduct>? products,
    Map<String, int>? cart,
    String? errorMessage,
  }) =>
      BuyNplState(
        status: status ?? this.status,
        products: products ?? this.products,
        cart: cart ?? this.cart,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [status, products, cart, errorMessage];
}
