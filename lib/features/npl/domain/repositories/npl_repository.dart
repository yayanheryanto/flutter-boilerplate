import 'package:fpdart/fpdart.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/npl/domain/entities/npl_cart_item.dart';
import 'package:emas/features/npl/domain/entities/npl_order.dart';
import 'package:emas/features/npl/domain/entities/npl_product.dart';
import 'package:emas/features/payment/domain/entities/payment_method.dart';

abstract class NplRepository {
  /// `GET /npl/products/{product_id}` — harga NPL & lokasi lelang.
  Future<Either<AppFailure, NplProduct>> getProduct(String productId);

  /// `GET /payment-methods`.
  Future<Either<AppFailure, List<PaymentMethod>>> getPaymentMethods();

  /// `POST /npl/orders` — buat pesanan dari keranjang; hasilnya `pending`
  /// dengan tagihan VA ([NplOrder.paymentId]).
  Future<Either<AppFailure, NplOrder>> createOrder({
    required List<NplCartItem> items,
    required String paymentMethodId,
  });

  /// `GET /npl/orders?status=&page=&per_page=` — mis. `pending` untuk tab Tagihan.
  Future<Either<AppFailure, NplPage<NplOrder>>> getOrders({
    required String status,
    required int page,
    required int perPage,
  });

  /// `GET /npl/numbers?status=&page=&per_page=` — mis. `active` untuk tab NPL Aktif.
  Future<Either<AppFailure, NplPage<PurchasedNpl>>> getNpls({
    required String status,
    required int page,
    required int perPage,
  });

  /// `GET /npl/orders/{order_id}` — status pesanan & nomor NPL (setelah `paid`).
  Future<Either<AppFailure, NplOrder>> getOrder(String orderId);
}
