import 'dart:math';

import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/npl/data/datasources/npl_endpoints.dart';

/// Mock NPL & pembayaran.
///
/// - `GET /npl/products/{product_id}`: `MM4` Rp5.000.000 (5 cabang), `MM2`
///   Rp1.000.000 (4 cabang); tiap cabang 2 jadwal (5 & 12 hari lagi); maks.
///   10 NPL per jadwal; lainnya → 404
/// - `GET /payment-methods`: 6 virtual account (logo lokal)
/// - `POST /npl/orders`: langsung `paid` (simulasi pembayaran berhasil) dan
///   menerbitkan nomor NPL 8 digit per NPL. Nomor ini diterima juga oleh
///   verifikasi NPL di live auction (lewat [isIssued], disambungkan di `mock_module`)
class NplMockApi {
  static const _delay = Duration(milliseconds: 500);
  static const _payDelay = Duration(milliseconds: 1500);

  static const _products = {
    'MM4': (
      name: 'Mobil',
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
      name: 'Motor',
      price: 1000000,
      branches: [
        ('JKS', 'Jakarta Selatan'),
        ('DPK', 'Depok'),
        ('BKS', 'Bekasi'),
        ('TNG', 'Tangerang'),
      ],
    ),
  };

  static const _paymentMethods = [
    ('mega_va', 'Bank Mega Virtual Account'),
    ('bca_va', 'BCA Virtual Account'),
    ('bri_va', 'BRI Virtual Account'),
    ('mandiri_va', 'Mandiri Virtual Account'),
    ('cimb_va', 'CIMB Niaga Virtual Account'),
    ('dki_va', 'Bank DKI Virtual Account'),
  ];

  /// Nomor NPL yang sudah diterbitkan selama app berjalan.
  static final _issued = <String>{};
  static final _rng = Random();
  static int _orderCounter = 0;

  /// Dipakai mock verifikasi NPL lelang.
  static bool isIssued(String nplNumber) => _issued.contains(nplNumber);

  List<MockRoute> get routes => [
        MockRoute.get(NplEndpoints.product, _product),
        MockRoute.get(NplEndpoints.paymentMethods, _methods),
        MockRoute.post(NplEndpoints.orders, _createOrder),
      ];

  /// Jadwal cabang: 5 hari lagi 10.00 & 12 hari lagi 13.00 (id stabil per tanggal).
  static List<({String id, DateTime startAt})> _schedulesOf(String productId, String branchCode) {
    final today = DateTime.now();
    final base = DateTime(today.year, today.month, today.day);
    return [
      for (final (days, hour) in const [(5, 10), (12, 13)])
        () {
          final start = base.add(Duration(days: days, hours: hour));
          final ymd = '${start.year}${start.month.toString().padLeft(2, '0')}${start.day.toString().padLeft(2, '0')}';
          return (id: 'SCH-$productId-$branchCode-$ymd', startAt: start);
        }(),
    ];
  }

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
          for (final (code, name) in product.branches)
            {
              'code': code,
              'name': name,
              'schedules': [
                for (final s in _schedulesOf(productId, code))
                  {'schedule_id': s.id, 'start_at': s.startAt.toIso8601String()},
              ],
            },
        ],
      },
      delay: _delay,
    );
  }

  MockResponse _methods(MockRequest req) => MockResponse.ok(
        {
          'items': [
            for (final (id, name) in _paymentMethods) {'id': id, 'name': name, 'logo_url': null},
          ],
        },
        delay: _delay,
      );

  MockResponse _createOrder(MockRequest req) {
    final items = (req.body['items'] as List?) ?? const [];
    final methodId = req.body['payment_method_id']?.toString() ?? '';
    final method = _paymentMethods.where((m) => m.$1 == methodId).firstOrNull;
    if (items.isEmpty) return MockResponse.error(422, 'Keranjang NPL kosong', code: 'EMPTY_ORDER', delay: _delay);
    if (method == null) {
      return MockResponse.error(422, 'Metode pembayaran tidak valid', code: 'INVALID_PAYMENT_METHOD', delay: _delay);
    }

    var total = 0;
    final npls = <Map<String, dynamic>>[];
    for (final raw in items) {
      final item = raw is Map ? raw : const {};
      final productId = item['product_id']?.toString() ?? '';
      final branchCode = item['branch_code']?.toString() ?? '';
      final scheduleId = item['schedule_id']?.toString() ?? '';
      final quantity = (item['quantity'] as num?)?.toInt() ?? 0;
      final product = _products[productId];
      final branch = product?.branches.where((b) => b.$1 == branchCode).firstOrNull;
      final schedule = _schedulesOf(productId, branchCode).where((s) => s.id == scheduleId).firstOrNull;
      if (product == null || branch == null || schedule == null || quantity < 1 || quantity > 10) {
        return MockResponse.error(422, 'Data pembelian NPL tidak valid', code: 'INVALID_ITEM', delay: _delay);
      }
      total += product.price * quantity;
      for (var i = 0; i < quantity; i++) {
        String number;
        do {
          number = '${10000000 + _rng.nextInt(89999999)}';
        } while (_issued.contains(number));
        _issued.add(number);
        npls.add({
          'npl_number': number,
          'product_id': productId,
          'branch_name': branch.$2,
          'schedule_start_at': schedule.startAt.toIso8601String(),
        });
      }
    }

    final now = DateTime.now();
    return MockResponse.ok(
      {
        'order_id': 'ORD-NPL-${now.millisecondsSinceEpoch}-${++_orderCounter}',
        'status': 'paid',
        'total_amount': total,
        'payment_method': {'id': method.$1, 'name': method.$2},
        'paid_at': now.toIso8601String(),
        'npls': npls,
      },
      delay: _payDelay,
    );
  }
}
