import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/npl/domain/entities/npl_product.dart';
import 'package:emas/features/npl/domain/usecases/get_npl_products_usecase.dart';

part 'buy_npl_state.dart';

/// Halaman Beli NPL: jenis NPL (`GET /npl/products`) + keranjang jumlah per
/// jenis. Bisa membeli beberapa NPL Mobil (`MM4`) dan Motor (`MM2`) sekaligus.
@injectable
class BuyNplCubit extends Cubit<BuyNplState> {
  final GetNplProductsUseCase _getProducts;

  BuyNplCubit(this._getProducts) : super(const BuyNplState());

  Future<void> load() async {
    emit(state.copyWith(status: BuyNplStatus.loading));
    final result = await _getProducts();
    if (isClosed) return;
    emit(result.fold(
      (failure) => state.copyWith(status: BuyNplStatus.failure, errorMessage: failure.message),
      (products) => state.copyWith(status: BuyNplStatus.loaded, products: products),
    ));
  }

  /// Atur jumlah NPL [productId]; 0 = hapus dari keranjang.
  void setQuantity(String productId, int quantity) {
    final cart = Map<String, int>.of(state.cart);
    if (quantity <= 0) {
      cart.remove(productId);
    } else {
      cart[productId] = quantity;
    }
    emit(state.copyWith(cart: cart));
  }
}
