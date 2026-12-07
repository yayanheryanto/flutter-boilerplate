/// Satu-satunya tempat path endpoint notifikasi (inbox) — dipakai Retrofit dan mock.
abstract final class InboxEndpoints {
  static const String list = '/notifications';
  static const String detail = '/notifications/{id}';
  static const String markRead = '/notifications/{id}/read';
  static const String markAllRead = '/notifications/read-all';

  /// Daftarkan / perbarui token push perangkat (setelah login & token baru).
  static const String devices = '/devices';

  /// Hapus token push perangkat (sebelum logout).
  static const String device = '/devices/{device_id}';
}
