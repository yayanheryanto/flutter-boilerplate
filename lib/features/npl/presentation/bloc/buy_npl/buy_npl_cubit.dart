import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/npl/domain/entities/npl_product.dart';

part 'buy_npl_state.dart';

/// Keranjang Beli NPL: jumlah NPL per jenis produk (`MM4` / `MM2`) dan lokasi
/// lelang. Bisa berisi beberapa jenis & lokasi sekaligus.
@injectable
class BuyNplCubit extends Cubit<BuyNplState> {
  BuyNplCubit() : super(const BuyNplState());

  /// Atur jumlah NPL [productId] di [branch]; 0 = hapus dari keranjang.
  void setItem({
    required String productId,
    required NplBranch branch,
    required int price,
    required int quantity,
  }) {
    final items = [
      for (final item in state.items)
        if (!(item.productId == productId && item.branch.code == branch.code)) item,
      if (quantity > 0) NplCartItem(productId: productId, branch: branch, price: price, quantity: quantity),
    ];
    emit(BuyNplState(items: items));
  }
}
