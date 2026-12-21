/// Satu-satunya tempat path endpoint auth (relatif ke `AppConfig.baseUrl`,
/// yang sudah berisi `/api/v1`).
///
/// Backend asli (Mega Lelang API): [login], [register], [generateOtp],
/// [verifyOtp], [refresh], [me], [logout]. Sisanya (lupa password) masih
/// dijawab mock (`auth_mock_api.dart`).
abstract final class AuthEndpoints {
  static const String login = '/auth/login';
  static const String register = '/auth/register';

  /// Kirim OTP registrasi 6 digit. Juga dipakai untuk kirim ulang (cooldown
  /// 60 detik, maksimal 3x per jam).
  static const String generateOtp = '/auth/otp/generate';

  /// Verifikasi OTP registrasi → akun `active` (tanpa token; user login).
  static const String verifyOtp = '/auth/otp/verify';

  static const String logout = '/auth/logout';
  static const String refresh = '/auth/refresh';

  /// Profil pemilik access token.
  static const String me = '/auth/me';

  /// Kirim ulang OTP lupa password (mock).
  static const String resendOtp = '/auth/otp/resend';

  /// Kirim OTP reset ke nomor HP → `OtpChallenge`.
  static const String forgotPassword = '/auth/password/forgot';

  /// Verifikasi OTP reset → `reset_token` sekali pakai.
  static const String verifyResetOtp = '/auth/password/verify-otp';

  /// Simpan password baru memakai `reset_token`.
  static const String resetPassword = '/auth/password/reset';
}
