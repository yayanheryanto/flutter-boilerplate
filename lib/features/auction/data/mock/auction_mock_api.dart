import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/auction/data/datasources/auction_endpoints.dart';

/// Mock `GET /auctions?product_id=`:
/// - `MM4` → 6 lelang mobil
/// - `MM2` → 6 lelang motor
/// - tanpa `product_id` → semua; `product_id` lain → `[]`
///
/// Mock `GET /auctions/{auction_id}` → detail (grade, info lelang, biaya
/// admin, detail barang); id tidak dikenal → 404.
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
      'price': 106000000,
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

  /// Data tambahan untuk `GET /auctions/{auction_id}` (per lelang).
  static const Map<String, Map<String, Object>> _details = {
    'AUC-MM4-001': {
      'year': '2021',
      'unit_block': 'A',
      'pic': {'name': 'Dinda', 'phone': '0817637826372'},
      'grades': ['A', 'D', 'B', 'C'],
      'specs': {
        'Tahun': '2021',
        'Transmisi': 'MT',
        'Kapasitas Mesin': '1.5',
        'Kilometer': '80.000 km',
        'Nomor Polisi': 'B4811BBC',
        'STNK': '2026-12-01',
        'BPKB': '14 Hari Kerja',
      },
    },
    'AUC-MM4-002': {
      'year': '2020',
      'unit_block': 'A',
      'pic': {'name': 'Dinda', 'phone': '0817637826372'},
      'grades': ['B', 'B', 'A', 'B'],
      'specs': {
        'Tahun': '2020',
        'Transmisi': 'MT',
        'Kapasitas Mesin': '1.5',
        'Kilometer': '65.320 km',
        'Nomor Polisi': 'B1290KJT',
        'STNK': '2027-03-14',
        'BPKB': '14 Hari Kerja',
      },
    },
    'AUC-MM4-003': {
      'year': '2021',
      'unit_block': 'B',
      'pic': {'name': 'Raka', 'phone': '081298765432'},
      'grades': ['A', 'B', 'A', 'A'],
      'specs': {
        'Tahun': '2021',
        'Transmisi': 'CVT',
        'Kapasitas Mesin': '1.2',
        'Kilometer': '41.870 km',
        'Nomor Polisi': 'B2671SFA',
        'STNK': '2026-11-20',
        'BPKB': '14 Hari Kerja',
      },
    },
    'AUC-MM4-004': {
      'year': '2022',
      'unit_block': 'B',
      'pic': {'name': 'Raka', 'phone': '081298765432'},
      'grades': ['A', 'A', 'A', 'B'],
      'specs': {
        'Tahun': '2022',
        'Transmisi': 'AT',
        'Kapasitas Mesin': '1.5',
        'Kilometer': '38.400 km',
        'Nomor Polisi': 'B1987PLM',
        'STNK': '2027-06-08',
        'BPKB': '14 Hari Kerja',
      },
    },
    'AUC-MM4-005': {
      'year': '2021',
      'unit_block': 'C',
      'pic': {'name': 'Sari', 'phone': '081377788899'},
      'grades': ['B', 'C', 'B', 'B'],
      'specs': {
        'Tahun': '2021',
        'Transmisi': 'AT',
        'Kapasitas Mesin': '1.5',
        'Kilometer': '52.110 km',
        'Nomor Polisi': 'F1543ABD',
        'STNK': '2027-01-25',
        'BPKB': '14 Hari Kerja',
      },
    },
    'AUC-MM4-006': {
      'year': '2019',
      'unit_block': 'C',
      'pic': {'name': 'Sari', 'phone': '081377788899'},
      'grades': ['C', 'C', 'B', 'C'],
      'specs': {
        'Tahun': '2019',
        'Transmisi': 'MT',
        'Kapasitas Mesin': '1.5',
        'Kilometer': '97.640 km',
        'Nomor Polisi': 'F1122KLM',
        'STNK': '2026-09-30',
        'BPKB': '14 Hari Kerja',
      },
    },
    'AUC-MM2-001': {
      'year': '2022',
      'unit_block': 'D',
      'pic': {'name': 'Bayu', 'phone': '081212341234'},
      'grades': ['A', 'B', 'A', 'A'],
      'specs': {
        'Tahun': '2022',
        'Transmisi': 'Matic',
        'Kapasitas Mesin': '110',
        'Kilometer': '12.400 km',
        'Nomor Polisi': 'B3456UJK',
        'STNK': '2027-02-11',
        'BPKB': '14 Hari Kerja',
      },
    },
    'AUC-MM2-002': {
      'year': '2021',
      'unit_block': 'D',
      'pic': {'name': 'Bayu', 'phone': '081212341234'},
      'grades': ['B', 'B', 'A', 'B'],
      'specs': {
        'Tahun': '2021',
        'Transmisi': 'Matic',
        'Kapasitas Mesin': '155',
        'Kilometer': '21.900 km',
        'Nomor Polisi': 'B4521TRE',
        'STNK': '2026-10-05',
        'BPKB': '14 Hari Kerja',
      },
    },
    'AUC-MM2-003': {
      'year': '2022',
      'unit_block': 'E',
      'pic': {'name': 'Nita', 'phone': '085711223344'},
      'grades': ['A', 'A', 'A', 'A'],
      'specs': {
        'Tahun': '2022',
        'Transmisi': 'Matic',
        'Kapasitas Mesin': '125',
        'Kilometer': '9.870 km',
        'Nomor Polisi': 'B6677SDA',
        'STNK': '2027-04-19',
        'BPKB': '14 Hari Kerja',
      },
    },
    'AUC-MM2-004': {
      'year': '2021',
      'unit_block': 'E',
      'pic': {'name': 'Nita', 'phone': '085711223344'},
      'grades': ['B', 'C', 'B', 'B'],
      'specs': {
        'Tahun': '2021',
        'Transmisi': 'Matic',
        'Kapasitas Mesin': '155',
        'Kilometer': '18.250 km',
        'Nomor Polisi': 'B3312PKL',
        'STNK': '2026-12-28',
        'BPKB': '14 Hari Kerja',
      },
    },
    'AUC-MM2-005': {
      'year': '2022',
      'unit_block': 'E',
      'pic': {'name': 'Nita', 'phone': '085711223344'},
      'grades': ['A', 'B', 'A', 'B'],
      'specs': {
        'Tahun': '2022',
        'Transmisi': 'Matic',
        'Kapasitas Mesin': '160',
        'Kilometer': '15.600 km',
        'Nomor Polisi': 'B5543WQA',
        'STNK': '2027-05-02',
        'BPKB': '14 Hari Kerja',
      },
    },
    'AUC-MM2-006': {
      'year': '2020',
      'unit_block': 'F',
      'pic': {'name': 'Bayu', 'phone': '081212341234'},
      'grades': ['C', 'C', 'B', 'C'],
      'specs': {
        'Tahun': '2020',
        'Transmisi': 'Bebek',
        'Kapasitas Mesin': '115',
        'Kilometer': '33.480 km',
        'Nomor Polisi': 'F6655QWE',
        'STNK': '2026-08-17',
        'BPKB': '14 Hari Kerja',
      },
    },
  };

  static const _gradeNames = ['Interior', 'Eksterior', 'Rangka', 'Mesin'];

  List<MockRoute> get routes => [
        MockRoute.get(AuctionEndpoints.auctions, _list),
        MockRoute.get(AuctionEndpoints.auctionDetail, _detail),
      ];

  MockResponse _detail(MockRequest req) {
    final id = req.pathParams['auction_id'];
    final item = _auctions.where((a) => a['auction_id'] == id).firstOrNull;
    final extra = _details[id];
    if (item == null || extra == null) {
      return MockResponse.error(404, 'Lelang tidak ditemukan', delay: const Duration(milliseconds: 600));
    }
    final grades = extra['grades']! as List<String>;
    final specs = extra['specs']! as Map<String, String>;
    return MockResponse.ok({
      'auction_id': item['auction_id'],
      'product_id': item['product_id'],
      'name': item['name'],
      'year': extra['year'],
      'base_price': item['price'],
      'ppn_percent': 10,
      'image_url': item['image_url'],
      'grades': [
        for (var i = 0; i < _gradeNames.length; i++) {'name': _gradeNames[i], 'grade': grades[i]},
      ],
      'auction_date': item['auction_date'],
      'location': item['location'],
      'unit_block': extra['unit_block'],
      'pic': extra['pic'],
      'admin_fee': 2500000,
      'specs': [
        for (final e in specs.entries) {'label': e.key, 'value': e.value},
      ],
    }, delay: const Duration(milliseconds: 600));
  }

  MockResponse _list(MockRequest req) {
    final productId = req.query['product_id']?.toString().trim() ?? '';
    final items = productId.isEmpty ? _auctions : _auctions.where((a) => a['product_id'] == productId).toList();
    return MockResponse.ok(items, delay: const Duration(milliseconds: 600));
  }
}
