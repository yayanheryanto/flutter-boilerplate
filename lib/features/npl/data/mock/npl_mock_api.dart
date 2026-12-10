import 'dart:math';

import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/core/network/models/pagination_model.dart';
import 'package:emas/features/npl/data/datasources/npl_endpoints.dart';

/// Mock NPL & pembayaran.
///
/// - `GET /npl/products/{product_id}`: `MM4` Rp5.000.000 (5 cabang), `MM2`
///   Rp1.000.000 (4 cabang); tiap cabang 2 jadwal (5 & 12 hari lagi); maks.
///   10 NPL per jadwal; lainnya → 404
/// - `GET /payment-methods`: 6 virtual account (logo lokal)
/// - `POST /npl/orders`: pesanan `pending` + tagihan VA (dibuat lewat
///   [createPayment], yaitu mock pembayaran — disambungkan di `mock_module`)
/// - `GET /npl/orders?status=`: daftar pesanan (tab Tagihan: `pending`)
/// - `GET /npl/orders/{order_id}`: status mengikuti tagihannya ([paymentStateOf]);
///   begitu `paid`, nomor NPL 8 digit diterbitkan per NPL. Nomor ini diterima
///   juga oleh verifikasi NPL di live auction (lewat [isIssued])
/// - `GET /npl/numbers?status=active`: NPL dari pesanan lunas yang jadwalnya belum lewat
///
/// Data awal (sekali per app berjalan): 2 tagihan `pending` + 1 pesanan lunas
/// berisi 3 NPL aktif.
class NplMockApi {
  /// Membuat tagihan VA, mengembalikan `payment_id`.
  final String Function({
    required int amount,
    required String methodId,
    required String methodName,
    required String referenceType,
    required String referenceId,
    Duration expiresIn,
    bool paid,
  })? createPayment;

  /// Status tagihan (null = tidak dikenal).
  final ({String status, DateTime? paidAt, DateTime expiredAt})? Function(String paymentId)? paymentStateOf;

  NplMockApi({this.createPayment, this.paymentStateOf}) {
    if (!_seeded && createPayment != null) {
      _seeded = true;
      _seed();
    }
  }

  static bool _seeded = false;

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
  static final _orders = <String, _MockOrder>{};
  static final _rng = Random();
  static int _orderCounter = 0;

  /// Dipakai mock verifikasi NPL lelang.
  static bool isIssued(String nplNumber) => _issued.contains(nplNumber);

  List<MockRoute> get routes => [
        MockRoute.get(NplEndpoints.product, _product),
        MockRoute.get(NplEndpoints.paymentMethods, _methods),
        MockRoute.post(NplEndpoints.orders, _createOrder),
        MockRoute.get(NplEndpoints.orders, _orderList),
        MockRoute.get(NplEndpoints.orderDetail, _orderDetail),
        MockRoute.get(NplEndpoints.numbers, _nplList),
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

    final lines = <_MockOrderLine>[];
    for (final raw in items) {
      final item = raw is Map ? raw : const {};
      final line = _lineOf(
        item['product_id']?.toString() ?? '',
        item['branch_code']?.toString() ?? '',
        item['schedule_id']?.toString() ?? '',
        (item['quantity'] as num?)?.toInt() ?? 0,
      );
      if (line == null) {
        return MockResponse.error(422, 'Data pembelian NPL tidak valid', code: 'INVALID_ITEM', delay: _delay);
      }
      lines.add(line);
    }
    final order = _addOrder(lines, method);
    return MockResponse.ok(_orderJson(order), delay: _payDelay);
  }

  MockResponse _orderList(MockRequest req) {
    _sync();
    final status = req.query['status']?.toString();
    final items = _orders.values.where((o) => status == null || status.isEmpty || _statusOf(o) == status).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return _paged(req, [for (final o in items) _orderJson(o)]);
  }

  MockResponse _orderDetail(MockRequest req) {
    _sync();
    final order = _orders[req.pathParams['order_id'] ?? ''];
    if (order == null) return MockResponse.error(404, 'Pesanan tidak ditemukan', delay: _delay);
    return MockResponse.ok(_orderJson(order), delay: _delay);
  }

  MockResponse _nplList(MockRequest req) {
    _sync();
    final status = req.query['status']?.toString();
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    final npls = [
      for (final o in _orders.values)
        for (final n in o.npls)
          // Aktif = jadwal lelangnya hari ini atau nanti.
          if (status != 'active' || !DateTime.parse(n['schedule_start_at'] as String).isBefore(startOfToday)) n,
    ]..sort((a, b) => (a['schedule_start_at'] as String).compareTo(b['schedule_start_at'] as String));
    return _paged(req, npls);
  }

  MockResponse _paged(MockRequest req, List<Map<String, dynamic>> all) {
    final page = (int.tryParse('${req.query['page'] ?? ''}') ?? 1).clamp(1, 1 << 20);
    final perPage = (int.tryParse('${req.query['per_page'] ?? ''}') ?? 10).clamp(1, 50);
    return MockResponse.ok(
      {
        'items': all.skip((page - 1) * perPage).take(perPage).toList(),
        'pagination': PaginationModel.toJsonFor(page: page, perPage: perPage, total: all.length),
      },
      delay: _delay,
    );
  }

  _MockOrderLine? _lineOf(String productId, String branchCode, String scheduleId, int quantity) {
    final product = _products[productId];
    final branch = product?.branches.where((b) => b.$1 == branchCode).firstOrNull;
    final schedule = _schedulesOf(productId, branchCode).where((s) => s.id == scheduleId).firstOrNull;
    if (product == null || branch == null || schedule == null || quantity < 1 || quantity > 10) return null;
    return (
      productId: productId,
      productName: product.name,
      branchName: branch.$2,
      startAt: schedule.startAt,
      quantity: quantity,
      price: product.price,
    );
  }

  _MockOrder _addOrder(
    List<_MockOrderLine> lines,
    (String, String) method, {
    Duration expiresIn = const Duration(hours: 24),
    bool paid = false,
  }) {
    final now = DateTime.now();
    final orderId = 'ORD-NPL-${now.millisecondsSinceEpoch}-${++_orderCounter}';
    final total = lines.fold(0, (sum, l) => sum + l.price * l.quantity);
    final paymentId = createPayment?.call(
          amount: total,
          methodId: method.$1,
          methodName: method.$2,
          referenceType: 'npl_order',
          referenceId: orderId,
          expiresIn: expiresIn,
          paid: paid,
        ) ??
        '';
    final order = _MockOrder(
      orderId: orderId,
      paymentId: paymentId,
      methodId: method.$1,
      methodName: method.$2,
      total: total,
      lines: lines,
      createdAt: now,
    );
    _orders[orderId] = order;
    return order;
  }

  /// Tagihan & NPL aktif contoh.
  void _seed() {
    String sch(String product, String branch, int index) => _schedulesOf(product, branch)[index].id;
    final mega = _paymentMethods[0];
    final bca = _paymentMethods[1];
    final mandiri = _paymentMethods[3];

    _addOrder([_lineOf('MM4', 'JKS', sch('MM4', 'JKS', 0), 1)!], bca, expiresIn: const Duration(hours: 5));
    _addOrder(
      [
        _lineOf('MM2', 'BKS', sch('MM2', 'BKS', 1), 2)!,
        _lineOf('MM4', 'TNG', sch('MM4', 'TNG', 0), 1)!,
      ],
      mandiri,
      expiresIn: const Duration(hours: 20),
    );
    _addOrder(
      [
        _lineOf('MM4', 'JKT', sch('MM4', 'JKT', 0), 2)!,
        _lineOf('MM2', 'DPK', sch('MM2', 'DPK', 1), 1)!,
      ],
      mega,
      paid: true,
    );
    _sync();
  }

  String _statusOf(_MockOrder o) => paymentStateOf?.call(o.paymentId)?.status ?? 'pending';

  /// Pesanan yang tagihannya sudah lunas → terbitkan nomor NPL (sekali).
  void _sync() {
    for (final order in _orders.values) {
      final state = paymentStateOf?.call(order.paymentId);
      final paidAt = state?.paidAt;
      if (paidAt == null || order.npls.isNotEmpty) continue;
      for (final line in order.lines) {
        for (var i = 0; i < line.quantity; i++) {
          String number;
          do {
            number = '${10000000 + _rng.nextInt(89999999)}';
          } while (_issued.contains(number));
          _issued.add(number);
          order.npls.add({
            'npl_number': number,
            'order_id': order.orderId,
            'product_id': line.productId,
            'product_name': line.productName,
            'branch_name': line.branchName,
            'schedule_start_at': line.startAt.toIso8601String(),
          });
        }
      }
    }
  }

  Map<String, dynamic> _orderJson(_MockOrder o) {
    final state = paymentStateOf?.call(o.paymentId);
    return {
      'order_id': o.orderId,
      'payment_id': o.paymentId,
      'status': state?.status ?? 'pending',
      'total_amount': o.total,
      'payment_method': {'id': o.methodId, 'name': o.methodName},
      'expired_at': state?.expiredAt.toIso8601String(),
      'paid_at': state?.paidAt?.toIso8601String(),
      'items': [
        for (final l in o.lines)
          {
            'product_id': l.productId,
            'product_name': l.productName,
            'branch_name': l.branchName,
            'schedule_start_at': l.startAt.toIso8601String(),
            'quantity': l.quantity,
            'price': l.price,
          },
      ],
      'npls': o.npls,
    };
  }
}

typedef _MockOrderLine = ({
  String productId,
  String productName,
  String branchName,
  DateTime startAt,
  int quantity,
  int price,
});

class _MockOrder {
  final String orderId;
  final String paymentId;
  final String methodId;
  final String methodName;
  final int total;
  final List<_MockOrderLine> lines;
  final DateTime createdAt;
  final npls = <Map<String, dynamic>>[];

  _MockOrder({
    required this.orderId,
    required this.paymentId,
    required this.methodId,
    required this.methodName,
    required this.total,
    required this.lines,
    required this.createdAt,
  });
}
