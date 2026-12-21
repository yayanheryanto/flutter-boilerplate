/// Path endpoint profil pengguna (relatif ke `AppConfig.baseUrl`).
abstract final class ProfileEndpoints {
  /// Data user yang sedang login — backend asli `GET /api/v1/auth/me`.
  static const String profile = '/auth/me';
}
