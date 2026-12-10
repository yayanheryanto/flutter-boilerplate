import 'package:fpdart/fpdart.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/npl/domain/entities/npl_product.dart';

abstract class NplRepository {
  /// `GET /npl/products` — jenis NPL & harga.
  Future<Either<AppFailure, List<NplProduct>>> getProducts();
}
