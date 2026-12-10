import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/npl/domain/entities/npl_cart_item.dart';

part 'buy_npl_state.dart';

/// Keranjang Beli NPL: jumlah NPL per jenis produk (`MM4` / `MM2`), lokasi
/// lelang dan jadwal. Bisa berisi beberapa jenis, lokasi & jadwal sekaligus.
@injectable
class BuyNplCubit extends Cubit<BuyNplState> {
  BuyNplCubit() : super(const BuyNplState());

  /// Tambah / ubah baris keranjang; `quantity` 0 = hapus baris itu.
  void setItem(NplCartItem item) {
    final items = [
      for (final existing in state.items)
        if (existing.key != item.key) existing,
      if (item.quantity > 0) item,
    ];
    emit(BuyNplState(items: items));
  }
}
