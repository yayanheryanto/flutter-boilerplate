import 'dart:math';

import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/payment/data/datasources/payment_endpoints.dart';

/// Mock tagihan virtual account.
///
/// Tagihan dibuat oleh mock fitur lain lewat [create] (mis. `POST /npl/orders`,
/// disambungkan di `mock_module`). Simulasi:
/// - status `pending` sampai **disimulasikan bayar** lewat
///   `POST /payments/{payment_id}/simulate-paid` (tombol "Simulasi Bayar" di
///   halaman Cara Pembayaran, hanya saat mock). Membuka halaman saja tidak
///   mengubah status.
/// - batas bayar default 24 jam; lewat dari itu dan belum bayar → `expired`
///
/// `GET /payments/{payment_id}` → detail + status + `reference` (pemilik
/// tagihan, mis. `npl_order`) + `instructions` (panduan VA per bank); id tak
/// dikenal → 404.
class PaymentMockApi {
  static const _delay = Duration(milliseconds: 400);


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

  List<MockRoute> get routes => [
        MockRoute.get(PaymentEndpoints.detail, _detail),
        MockRoute.post(PaymentEndpoints.simulatePaid, _simulatePaid),
      ];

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
    )..paidAt = paid ? now : null;
    return id;
  }

  /// Status tagihan untuk mock pesanan (`pending` / `paid` / `expired`).
  static ({String status, DateTime? paidAt, DateTime expiredAt})? stateOf(String paymentId) {
    final p = _payments[paymentId];
    if (p == null) return null;
    return (status: p.statusAt(DateTime.now()), paidAt: p.paidAt, expiredAt: p.expiredAt);
  }

  MockResponse _detail(MockRequest req) {
    final p = _payments[req.pathParams['payment_id'] ?? ''];
    if (p == null) return MockResponse.error(404, 'Tagihan tidak ditemukan', delay: _delay);
    return MockResponse.ok(_json(p), delay: _delay);
  }

  MockResponse _simulatePaid(MockRequest req) {
    final p = _payments[req.pathParams['payment_id'] ?? ''];
    if (p == null) return MockResponse.error(404, 'Tagihan tidak ditemukan', delay: _delay);
    final now = DateTime.now();
    if (p.statusAt(now) == 'expired') {
      return MockResponse.error(422, 'Tagihan sudah kedaluwarsa', code: 'PAYMENT_EXPIRED', delay: _delay);
    }
    p.paidAt ??= now;
    return MockResponse.ok(_json(p), delay: _delay);
  }

  Map<String, dynamic> _json(_MockPayment p) => {
        'payment_id': p.id,
        'status': p.statusAt(DateTime.now()),
        'payment_method': {'id': p.methodId, 'name': p.methodName},
        'bank_name': p.bankName,
        'va_number': p.vaNumber,
        'amount': p.amount,
        'expired_at': p.expiredAt.toIso8601String(),
        'paid_at': p.paidAt?.toIso8601String(),
        'reference': {'type': p.referenceType, 'id': p.referenceId},
        'instructions': _vaInstructions(p.bankName),
      };

  /// Panduan bayar virtual account generik per bank.
  static List<Map<String, dynamic>> _vaInstructions(String bankName) => [
        {
          'title': 'ATM $bankName',
          'steps': [
            'Masukkan kartu ATM dan PIN **$bankName** Anda',
            'Pilih menu **Transaksi Lainnya** lalu **Transfer**',
            'Pilih **Virtual Account**',
            'Masukkan nomor virtual account di atas',
            'Periksa nama & nominal tagihan, lalu konfirmasi',
            'Simpan struk sebagai bukti pembayaran',
          ],
        },
        {
          'title': 'Mobile Banking $bankName',
          'steps': [
            'Login ke aplikasi **Mobile Banking $bankName**',
            'Pilih menu **Transfer** lalu **Virtual Account**',
            'Masukkan nomor virtual account di atas',
            'Periksa nama & nominal tagihan',
            'Masukkan PIN untuk menyelesaikan pembayaran',
          ],
        },
        {
          'title': 'Internet Banking $bankName',
          'steps': [
            'Login ke **Internet Banking $bankName**',
            'Pilih menu **Pembayaran** lalu **Virtual Account**',
            'Masukkan nomor virtual account di atas',
            'Periksa nominal tagihan, lalu konfirmasi dengan token/OTP',
            'Simpan bukti pembayaran',
          ],
        },
      ];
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

  /// Waktu lunas (seed lunas, atau setelah simulasi bayar).
  DateTime? paidAt;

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

  String statusAt(DateTime now) => paidAt != null ? 'paid' : (now.isAfter(expiredAt) ? 'expired' : 'pending');
}
