import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/npl/domain/entities/npl_product.dart';
import 'package:emas/features/npl/domain/usecases/get_npl_product_usecase.dart';

part 'npl_product_state.dart';

/// Bottom sheet Beli NPL: memuat harga & lokasi lelang satu jenis produk.
@injectable
class NplProductCubit extends Cubit<NplProductState> {
  final GetNplProductUseCase _getProduct;

  NplProductCubit(this._getProduct) : super(const NplProductState());

  Future<void> load(String productId) async {
    emit(const NplProductState());
    final result = await _getProduct(productId);
    if (isClosed) return;
    emit(result.fold(
      (failure) => NplProductState(status: NplProductStatus.failure, errorMessage: failure.message),
      (product) => NplProductState(status: NplProductStatus.loaded, product: product),
    ));
  }
}
