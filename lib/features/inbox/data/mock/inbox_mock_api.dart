import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/inbox/data/datasources/inbox_endpoints.dart';

/// Backend palsu untuk notifikasi. Dipakai selama `AppConfig.useMock`.
///
/// - `GET /notifications` → semua notifikasi (urut terbaru) + `unread_count`
/// - `GET /notifications/{id}` → satu notifikasi; id tidak dikenal → 404
/// - `POST /notifications/{id}/read` → tandai dibaca; id tidak dikenal → 404
/// - `POST /notifications/read-all` → tandai semua dibaca
/// - `POST /devices` → simpan token push (`device_id`, `fcm_token`, `platform`);
///   field kosong / platform lain → 422
/// - `DELETE /devices/{device_id}` → hapus token push (selalu 200)
///
/// Waktu dibuat relatif terhadap saat aplikasi dibuka (hari ini, kemarin,
/// beberapa hari lalu) agar pengelompokan di halaman terlihat. Status dibaca
/// disimpan di memori (kembali semula saat aplikasi ditutup).
class InboxMockApi {
  static final DateTime _now = DateTime.now();

  static String _ago({int days = 0, int hours = 0, int minutes = 0}) =>
      _now.subtract(Duration(days: days, hours: hours, minutes: minutes)).toIso8601String();

  static final List<Map<String, dynamic>> _items = [
    // 1. Waktu lelang terbaru
    {
      'id': 'notif-1',
      'type': 'auction_schedule',
      'title': 'Jadwal lelang baru',
      'message': 'Lelang Motor Mega Finance Fatmawati akan dimulai 12 Des 2026 pukul 10.00 WIB. '
          'Siapkan deposit dan ikuti lelang tepat waktu.',
      'created_at': _ago(minutes: 25),
      'is_read': false,
      'data': {'auction_id': 'auc-101', 'auction_name': 'Lelang Motor Mega Finance Fatmawati', 'starts_at': '2026-12-12T10:00:00.000'},
    },
    // 2a. Pemenang lelang — menang
    {
      'id': 'notif-2',
      'type': 'auction_won',
      'title': 'Selamat! Anda memenangkan lelang',
      'message': 'Anda menjadi pemenang lelang HONDA BEAT 2022 dengan harga Rp12.500.000. '
          'Segera lakukan pelunasan sebelum 5 Des 2026 pukul 23.59 WIB.',
      'created_at': _ago(hours: 3),
      'is_read': false,
      'data': {'auction_id': 'auc-88', 'auction_name': 'HONDA BEAT 2022', 'amount': '12500000', 'payment_due_at': '2026-12-05T23:59:00.000'},
    },
    // 2b. Pemenang lelang — tidak menang
    {
      'id': 'notif-3',
      'type': 'auction_lost',
      'title': 'Lelang telah berakhir',
      'message': 'Anda belum menjadi pemenang lelang TOYOTA AVANZA 1.5. '
          'Deposit Anda akan dikembalikan ke rekening terdaftar.',
      'created_at': _ago(days: 1, hours: 2),
      'is_read': false,
      'data': {'auction_id': 'auc-77', 'auction_name': 'TOYOTA AVANZA 1.5'},
    },
    // 3. Pengembalian deposit (karena tidak menang)
    {
      'id': 'notif-4',
      'type': 'deposit_refund',
      'title': 'Deposit dikembalikan',
      'message': 'Deposit lelang sebesar Rp5.000.000 untuk TOYOTA AVANZA 1.5 telah dikembalikan '
          'ke rekening BANK BNI ****3566. Dana masuk maksimal 3 hari kerja.',
      'created_at': _ago(days: 1, hours: 1),
      'is_read': true,
      'data': {'auction_id': 'auc-77', 'amount': '5000000', 'bank_name': 'BANK BNI', 'bank_account': '****3566'},
    },
    {
      'id': 'notif-5',
      'type': 'auction_schedule',
      'title': 'Lelang dimulai 1 jam lagi',
      'message': 'Lelang Mobil Jakarta Selatan dimulai pukul 11.00 WIB. Pastikan koneksi internet stabil.',
      'created_at': _ago(days: 4),
      'is_read': true,
      'data': {'auction_id': 'auc-64', 'auction_name': 'Lelang Mobil Jakarta Selatan'},
    },
  ];

  List<MockRoute> get routes => [
        MockRoute.get(InboxEndpoints.list, _list),
        MockRoute.get(InboxEndpoints.detail, _detail),
        MockRoute.post(InboxEndpoints.markRead, _markRead),
        MockRoute.post(InboxEndpoints.markAllRead, _markAllRead),
        MockRoute.post(InboxEndpoints.devices, _registerDevice),
        MockRoute.delete(InboxEndpoints.device, _unregisterDevice),
      ];

  /// Token push terdaftar per device id (memori).
  static final Map<String, Map<String, dynamic>> _devices = {};

  MockResponse _registerDevice(MockRequest req) {
    final body = req.body;
    String field(String key) => body[key]?.toString().trim() ?? '';
    final errors = <String, List<String>>{
      if (field('device_id').isEmpty) 'device_id': ['device_id wajib diisi'],
      if (field('fcm_token').isEmpty) 'fcm_token': ['fcm_token wajib diisi'],
      if (!const {'android', 'ios'}.contains(field('platform'))) 'platform': ['platform harus android atau ios'],
    };
    if (errors.isNotEmpty) return MockResponse.error(422, errors.values.first.first, errors: errors);
    _devices[field('device_id')] = Map.of(body);
    return const MockResponse.ok(null);
  }

  MockResponse _unregisterDevice(MockRequest req) {
    _devices.remove(req.pathParams['device_id']);
    return const MockResponse.ok(null);
  }

  MockResponse _list(MockRequest req) {
    final items = [..._items]
      ..sort((a, b) => (b['created_at'] as String).compareTo(a['created_at'] as String));
    return MockResponse.ok({
      'items': items,
      'unread_count': items.where((e) => e['is_read'] != true).length,
    });
  }

  MockResponse _detail(MockRequest req) {
    final id = req.pathParams['id'];
    for (final item in _items) {
      if (item['id'] == id) return MockResponse.ok(item, delay: const Duration(milliseconds: 400));
    }
    return MockResponse.error(404, 'Notifikasi tidak ditemukan', code: 'NOTIFICATION_NOT_FOUND');
  }

  MockResponse _markRead(MockRequest req) {
    final id = req.pathParams['id'];
    for (final item in _items) {
      if (item['id'] == id) {
        item['is_read'] = true;
        return const MockResponse.ok({'message': 'Notifikasi ditandai dibaca'}, delay: Duration(milliseconds: 200));
      }
    }
    return MockResponse.error(404, 'Notifikasi tidak ditemukan', code: 'NOTIFICATION_NOT_FOUND');
  }

  MockResponse _markAllRead(MockRequest req) {
    for (final item in _items) {
      item['is_read'] = true;
    }
    return const MockResponse.ok({'message': 'Semua notifikasi ditandai dibaca'}, delay: Duration(milliseconds: 300));
  }
}
