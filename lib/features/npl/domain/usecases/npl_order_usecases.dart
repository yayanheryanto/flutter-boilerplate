import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/npl/domain/entities/npl_cart_item.dart';
import 'package:emas/features/npl/domain/entities/npl_order.dart';
import 'package:emas/features/npl/domain/repositories/npl_repository.dart';
import 'package:emas/features/payment/domain/entities/payment_method.dart';

/// Metode pembayaran untuk popup "Metode Pembayaran".
@injectable
class GetPaymentMethodsUseCase extends UseCaseNoParams<List<PaymentMethod>> {
  final NplRepository _repository;
  GetPaymentMethodsUseCase(this._repository);

  @override
  Future<Either<AppFailure, List<PaymentMethod>>> call() => _repository.getPaymentMethods();
}

/// Buat pesanan NPL dari keranjang (menghasilkan tagihan VA).
@injectable
class CreateNplOrderUseCase extends UseCase<NplOrder, ({List<NplCartItem> items, String paymentMethodId})> {
  final NplRepository _repository;
  CreateNplOrderUseCase(this._repository);

  @override
  Future<Either<AppFailure, NplOrder>> call(({List<NplCartItem> items, String paymentMethodId}) params) =>
      _repository.createOrder(items: params.items, paymentMethodId: params.paymentMethodId);
}

/// Detail pesanan NPL (halaman Pembelian NPL Berhasil).
@injectable
class GetNplOrderUseCase extends UseCase<NplOrder, String> {
  final NplRepository _repository;
  GetNplOrderUseCase(this._repository);

  @override
  Future<Either<AppFailure, NplOrder>> call(String orderId) => _repository.getOrder(orderId);
}

/// Tab Tagihan: pesanan NPL yang menunggu pembayaran.
@injectable
class GetNplBillsUseCase extends UseCase<NplPage<NplOrder>, ({int page, int perPage})> {
  final NplRepository _repository;
  GetNplBillsUseCase(this._repository);

  @override
  Future<Either<AppFailure, NplPage<NplOrder>>> call(({int page, int perPage}) params) =>
      _repository.getOrders(status: 'pending', page: params.page, perPage: params.perPage);
}

/// Tab NPL Aktif: nomor NPL yang sudah lunas dan jadwal lelangnya belum lewat.
@injectable
class GetActiveNplsUseCase extends UseCase<NplPage<PurchasedNpl>, ({int page, int perPage})> {
  final NplRepository _repository;
  GetActiveNplsUseCase(this._repository);

  @override
  Future<Either<AppFailure, NplPage<PurchasedNpl>>> call(({int page, int perPage}) params) =>
      _repository.getNpls(status: 'active', page: params.page, perPage: params.perPage);
}
