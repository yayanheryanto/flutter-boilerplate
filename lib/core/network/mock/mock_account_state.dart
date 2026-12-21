import 'dart:convert';

import 'package:hive_ce_flutter/hive_flutter.dart';

import 'package:emas/core/constants/constants.dart';

import 'package:emas/core/network/mock/mock_api.dart';

/// Status akun bersama antar mock fitur (auth, KYC, profil), agar perubahan di
/// satu fitur (mis. submit KYC) terlihat di fitur lain (`GET /profile`).
///
/// Hanya untuk mock; disimpan di memori (kembali semula saat aplikasi ditutup).
abstract final class MockAccountState {
  /// Akun yang dibekukan setelah login (login tetap berhasil; fitur lelang
  /// diblok). Akun yang dibekukan sebelum login ditolak di `/auth/login`.
  static final Set<String> _suspended = {'usr_verified_suspended'};

  static final Map<String, String> _kycStatus = {
    'usr_verified': 'verified',
    'usr_verified_suspended': 'verified',
  };
  static final Map<String, Map<String, dynamic>> _kycData = {};

  /// `unverified` | `verified`.
  static String kycStatusOf(String userId) => _kycStatus[userId] ?? 'unverified';

  /// `active` | `suspended`.
  static String accountStatusOf(String userId) => _suspended.contains(userId) ? 'suspended' : 'active';

  /// Dipanggil mock submit KYC yang berhasil: akun langsung `verified`;
  /// [data] = body submit.
  static void markKycVerified(String userId, Map<String, dynamic> data) {
    _kycStatus[userId] = 'verified';
    _kycData[userId] = Map.of(data)..remove('ktp_image_base64');
  }

  /// Body submit KYC terakhir milik [userId] (tanpa foto); `null` bila belum.
  static Map<String, dynamic>? kycDataOf(String userId) => _kycData[userId];

  /// User yang login, dibaca dari header `Authorization`.
  static String? userIdFrom(MockRequest req) {
    final header = req.header('Authorization') ?? '';
    return userIdFromToken(header.replaceFirst(RegExp(r'^Bearer\s+'), ''));
  }

  /// `user_id` dari access token: token mock lama
  /// (`mock-access-<user_id>-<timestamp>`), JWT (klaim `sub` / `user_id`,
  /// tanpa verifikasi tanda tangan), atau — untuk token opak backend asli
  /// (`at_...`) — `user_id` sesi yang tersimpan di Hive. Hanya untuk mock.
  static String? userIdFromToken(String token) {
    if (token.isEmpty) return null;
    final match = RegExp(r'^mock-access-(.+)-\d+$').firstMatch(token);
    if (match != null) return match.group(1);

    final parts = token.split('.');
    if (parts.length != 3) return _cachedUserId();
    try {
      final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      if (payload is! Map<String, dynamic>) return null;
      final id = payload['user_id'] ?? payload['sub'];
      return id is String && id.isNotEmpty ? id : null;
    } on FormatException {
      return null;
    }
  }

  /// `user_id` sesi login yang disimpan `AuthLocalDataSource`.
  static String? _cachedUserId() {
    try {
      final raw = Hive.box<dynamic>(Constants.authBox).get(Constants.userKey);
      if (raw is! String) return null;
      final json = jsonDecode(raw);
      final id = json is Map<String, dynamic> ? json['user_id'] : null;
      return id is String && id.isNotEmpty ? id : null;
    } catch (_) {
      return null;
    }
  }
}
