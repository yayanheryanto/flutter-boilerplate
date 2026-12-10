import 'dart:math';

import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/payment/data/datasources/payment_endpoints.dart';

/// Mock tagihan virtual account.
///
/// Tagihan dibuat oleh mock fitur lain lewat [create] (mis. `POST /npl/orders`,
/// disambungkan di `mock_module`). Simulasi:
/// - status `pending` saat dibuat; **otomatis `paid` [payAfter] setelah detail
///   tagihan pertama kali dibuka** (halaman Cara Pembayaran — anggap nasabah
///   lalu transfer ke VA). Tagihan yang tidak pernah dibuka tetap `pending`.
/// - batas bayar default 24 jam; lewat dari itu dan belum bayar → `expired`
///
/// `GET /payments/{payment_id}` → detail + status + `reference` (pemilik
/// tagihan, mis. `npl_order`); id tak dikenal → 404.
class PaymentMockApi {
  static const _delay = Duration(milliseconds: 400);

  /// Lama simulasi sampai tagihan dianggap dibayar (sejak pertama dibuka).
  static const payAfter = Duration(seconds: 15);

  /// Nama bank & prefix VA per metode pembayaran.
  static const _banks = {
    'mega_va': ('Bank Mega', '8899'),
    'bca_va': ('BCA', '3901'),
    'bri_va': ('BRI', '2620'),
    'mandiri_va': ('Mandiri', '8960'),
    'cimb_va': ('CIMB Niaga', '7015'),
    'dki_va': ('Bank DKI', '9300'),
  };

  static final _payments = <String, _MockPayment>{};
  static final _rng = Random();
  static int _counter = 0;

  List<MockRoute> get routes => [MockRoute.get(PaymentEndpoints.detail, _detail)];

  /// Membuat tagihan VA baru dan mengembalikan `payment_id`.
  static String create({
    required int amount,
    required String methodId,
    required String methodName,
    required String referenceType,
    required String referenceId,
    Duration expiresIn = const Duration(hours: 24),
    bool paid = false,
  }) {
    final now = DateTime.now();
    final id = 'PAY-${now.millisecondsSinceEpoch}-${++_counter}';
    final bank = _banks[methodId] ?? (methodName, '8800');
    final va = '${bank.$2}${List.generate(8, (_) => _rng.nextInt(10)).join()}';
    _payments[id] = _MockPayment(
      id: id,
      methodId: methodId,
      methodName: methodName,
      bankName: bank.$1,
      vaNumber: va,
      amount: amount,
      referenceType: referenceType,
      referenceId: referenceId,
      createdAt: now,
      expiredAt: now.add(expiresIn),
    )..forcedPaidAt = paid ? now : null;
    return id;
  }

  /// Status tagihan untuk mock pesanan (`pending` / `paid` / `expired`).
  static ({String status, DateTime? paidAt, DateTime expiredAt})? stateOf(String paymentId) {
    final p = _payments[paymentId];
    if (p == null) return null;
    final now = DateTime.now();
    final paidAt = p.paidAt(now);
    return (status: p.statusAt(now), paidAt: paidAt, expiredAt: p.expiredAt);
  }

  MockResponse _detail(MockRequest req) {
    final p = _payments[req.pathParams['payment_id'] ?? ''];
    if (p == null) return MockResponse.error(404, 'Tagihan tidak ditemukan', delay: _delay);
    final now = DateTime.now();
    p.firstViewedAt ??= now;
    final paidAt = p.paidAt(now);
    final status = p.statusAt(now);
    return MockResponse.ok(
      {
        'payment_id': p.id,
        'status': status,
        'payment_method': {'id': p.methodId, 'name': p.methodName},
        'bank_name': p.bankName,
        'va_number': p.vaNumber,
        'amount': p.amount,
        'expired_at': p.expiredAt.toIso8601String(),
        'paid_at': paidAt?.toIso8601String(),
        'reference': {'type': p.referenceType, 'id': p.referenceId},
      },
      delay: _delay,
    );
  }
}

class _MockPayment {
  final String id;
  final String methodId;
  final String methodName;
  final String bankName;
  final String vaNumber;
  final int amount;
  final String referenceType;
  final String referenceId;
  final DateTime createdAt;
  final DateTime expiredAt;

  /// Pertama kali `GET /payments/{id}` (halaman Cara Pembayaran dibuka).
  DateTime? firstViewedAt;

  /// Tagihan seed yang sudah lunas sejak dibuat.
  DateTime? forcedPaidAt;

  _MockPayment({
    required this.id,
    required this.methodId,
    required this.methodName,
    required this.bankName,
    required this.vaNumber,
    required this.amount,
    required this.referenceType,
    required this.referenceId,
    required this.createdAt,
    required this.expiredAt,
  });

  DateTime? paidAt(DateTime now) {
    if (forcedPaidAt != null) return forcedPaidAt;
    final viewed = firstViewedAt;
    if (viewed == null) return null;
    final at = viewed.add(PaymentMockApi.payAfter);
    return now.isBefore(at) || at.isAfter(expiredAt) ? null : at;
  }

  String statusAt(DateTime now) =>
      paidAt(now) != null ? 'paid' : (now.isAfter(expiredAt) ? 'expired' : 'pending');
}
