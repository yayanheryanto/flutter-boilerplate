import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/auction/data/datasources/auction_endpoints.dart';

/// Mock `GET /auctions?product_id=`:
/// - `MM4` → 6 lelang mobil
/// - `MM2` → 6 lelang motor
/// - tanpa `product_id` → semua; `product_id` lain → `[]`
class AuctionMockApi {
  /// Gambar contoh dari picsum.photos (seed per lelang).
  static String _image(String seed) => 'https://picsum.photos/seed/$seed/600/420';

  static const productCar = 'MM4';
  static const productMotorcycle = 'MM2';

  static final List<Map<String, dynamic>> _auctions = [
    {
      'auction_id': 'AUC-MM4-001',
      'product_id': 'MM4',
      'name': 'DAIHATSU GRAND MAX BV - 1.3',
      'price': 125000000,
      'location': 'Fatmawati',
      'auction_date': '2026-12-12T10:00:00+07:00',
      'image_url': _image('emas-auc-mm4-001'),
    },
    {
      'auction_id': 'AUC-MM4-002',
      'product_id': 'MM4',
      'name': 'TOYOTA AVANZA 1.5 G MT',
      'price': 145000000,
      'location': 'Fatmawati',
      'auction_date': '2026-12-13T10:00:00+07:00',
      'image_url': _image('emas-auc-mm4-002'),
    },
    {
      'auction_id': 'AUC-MM4-003',
      'product_id': 'MM4',
      'name': 'HONDA BRIO SATYA E CVT',
      'price': 110000000,
      'location': 'Jakarta Selatan',
      'auction_date': '2026-12-14T11:00:00+07:00',
      'image_url': _image('emas-auc-mm4-003'),
    },
    {
      'auction_id': 'AUC-MM4-004',
      'product_id': 'MM4',
      'name': 'MITSUBISHI XPANDER ULTIMATE',
      'price': 180000000,
      'location': 'Bekasi',
      'auction_date': '2026-12-15T13:00:00+07:00',
      'image_url': _image('emas-auc-mm4-004'),
    },
    {
      'auction_id': 'AUC-MM4-005',
      'product_id': 'MM4',
      'name': 'SUZUKI XL7 BETA AT',
      'price': 155000000,
      'location': 'Depok',
      'auction_date': '2026-12-16T10:00:00+07:00',
      'image_url': _image('emas-auc-mm4-005'),
    },
    {
      'auction_id': 'AUC-MM4-006',
      'product_id': 'MM4',
      'name': 'DAIHATSU TERIOS R MT',
      'price': 135000000,
      'location': 'Bogor',
      'auction_date': '2026-12-17T09:00:00+07:00',
      'image_url': _image('emas-auc-mm4-006'),
    },
    {
      'auction_id': 'AUC-MM2-001',
      'product_id': 'MM2',
      'name': 'HONDA BEAT CBS 2022',
      'price': 12500000,
      'location': 'Fatmawati',
      'auction_date': '2026-12-12T13:00:00+07:00',
      'image_url': _image('emas-auc-mm2-001'),
    },
    {
      'auction_id': 'AUC-MM2-002',
      'product_id': 'MM2',
      'name': 'YAMAHA NMAX 155 ABS 2021',
      'price': 22000000,
      'location': 'Tangerang',
      'auction_date': '2026-12-13T10:00:00+07:00',
      'image_url': _image('emas-auc-mm2-002'),
    },
    {
      'auction_id': 'AUC-MM2-003',
      'product_id': 'MM2',
      'name': 'HONDA VARIO 125 CBS 2022',
      'price': 16500000,
      'location': 'Jakarta Timur',
      'auction_date': '2026-12-14T09:00:00+07:00',
      'image_url': _image('emas-auc-mm2-003'),
    },
    {
      'auction_id': 'AUC-MM2-004',
      'product_id': 'MM2',
      'name': 'YAMAHA AEROX 155 VVA 2021',
      'price': 19500000,
      'location': 'Bekasi',
      'auction_date': '2026-12-15T10:00:00+07:00',
      'image_url': _image('emas-auc-mm2-004'),
    },
    {
      'auction_id': 'AUC-MM2-005',
      'product_id': 'MM2',
      'name': 'HONDA PCX 160 ABS 2022',
      'price': 27500000,
      'location': 'Depok',
      'auction_date': '2026-12-16T13:00:00+07:00',
      'image_url': _image('emas-auc-mm2-005'),
    },
    {
      'auction_id': 'AUC-MM2-006',
      'product_id': 'MM2',
      'name': 'SUZUKI NEX II 2020',
      'price': 8500000,
      'location': 'Bogor',
      'auction_date': '2026-12-18T10:00:00+07:00',
      'image_url': _image('emas-auc-mm2-006'),
    },
  ];

  List<MockRoute> get routes => [
        MockRoute.get(AuctionEndpoints.auctions, _list),
      ];

  MockResponse _list(MockRequest req) {
    final productId = req.query['product_id']?.toString().trim() ?? '';
    final items = productId.isEmpty ? _auctions : _auctions.where((a) => a['product_id'] == productId).toList();
    return MockResponse.ok(items, delay: const Duration(milliseconds: 600));
  }
}
