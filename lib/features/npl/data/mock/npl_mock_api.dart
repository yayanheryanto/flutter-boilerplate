import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/npl/data/datasources/npl_endpoints.dart';

/// Mock NPL.
///
/// `GET /npl/products/{product_id}`:
/// - `MM4` (mobil) → Rp5.000.000 / NPL, 5 cabang
/// - `MM2` (motor) → Rp1.000.000 / NPL, 4 cabang
/// - lainnya → 404
/// Maks. 10 NPL per lokasi per pembelian.
class NplMockApi {
  static const _delay = Duration(milliseconds: 500);

  static const _products = {
    'MM4': (
      price: 5000000,
      branches: [
        ('JKS', 'Jakarta Selatan'),
        ('JKT', 'Jakarta Timur'),
        ('BKS', 'Bekasi'),
        ('TNG', 'Tangerang'),
        ('BGR', 'Bogor'),
      ],
    ),
    'MM2': (
      price: 1000000,
      branches: [
        ('JKS', 'Jakarta Selatan'),
        ('DPK', 'Depok'),
        ('BKS', 'Bekasi'),
        ('TNG', 'Tangerang'),
      ],
    ),
  };

  List<MockRoute> get routes => [
        MockRoute.get(NplEndpoints.product, _product),
      ];

  MockResponse _product(MockRequest req) {
    final productId = req.pathParams['product_id'] ?? '';
    final product = _products[productId];
    if (product == null) return MockResponse.error(404, 'Jenis NPL tidak ditemukan', delay: _delay);
    return MockResponse.ok(
      {
        'product_id': productId,
        'price': product.price,
        'max_quantity': 10,
        'branches': [
          for (final (code, name) in product.branches) {'code': code, 'name': name},
        ],
      },
      delay: _delay,
    );
  }
}
