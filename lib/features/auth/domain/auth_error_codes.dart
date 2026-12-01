/// Kode error (`code` di body error) yang dikirim backend untuk fitur auth.
/// Dibandingkan dengan `AppFailure.code` untuk bercabang di BLoC.
abstract final class AuthErrorCodes {
  /// Login: nomor HP belum diverifikasi OTP (HTTP 403).
  static const String accountNotVerified = 'ACCOUNT_NOT_VERIFIED';

  /// Verifikasi OTP: kode salah (HTTP 422).
  static const String otpInvalid = 'OTP_INVALID';

  /// Verifikasi OTP: kode kedaluwarsa (HTTP 422).
  static const String otpExpired = 'OTP_EXPIRED';

  /// Request OTP: SMS gagal dikirim (HTTP 503).
  static const String otpDeliveryFailed = 'OTP_DELIVERY_FAILED';

  /// Login: nomor HP terdaftar tapi password salah (HTTP 401).
  static const String invalidCredentials = 'INVALID_CREDENTIALS';

  /// Login: nomor HP belum terdaftar (HTTP 404).
  static const String phoneNotRegistered = 'PHONE_NOT_REGISTERED';

  /// Login: akun dibekukan, user harus ke kantor Mega Finance (HTTP 403).
  static const String accountSuspended = 'ACCOUNT_SUSPENDED';

  /// Reset password: reset token tidak valid / kedaluwarsa (HTTP 422).
  /// User harus mengulang alur lupa password.
  static const String resetTokenExpired = 'RESET_TOKEN_EXPIRED';
}
