import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/npl/data/datasources/npl_endpoints.dart';

/// Mock NPL.
///
/// `GET /npl/products` → NPL Mobil (`MM4`) Rp5.000.000 dan Motor (`MM2`)
/// Rp1.000.000, maks. 10 per jenis per pembelian.
class NplMockApi {
  static const _delay = Duration(milliseconds: 500);

  List<MockRoute> get routes => [
        MockRoute.get(NplEndpoints.products, _products),
      ];

  MockResponse _products(MockRequest req) => MockResponse.ok(
        {
          'items': [
            {'product_id': 'MM4', 'name': 'Mobil', 'price': 5000000, 'max_quantity': 10},
            {'product_id': 'MM2', 'name': 'Motor', 'price': 1000000, 'max_quantity': 10},
          ],
        },
        delay: _delay,
      );
}
