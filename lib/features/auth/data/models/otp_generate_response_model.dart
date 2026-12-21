import 'package:emas/core/utils/date_converter.dart';
import 'package:emas/features/auth/domain/entities/otp_challenge.dart';

/// Isi `response` dari `POST AuthEndpoints.generateOtp`.
///
/// ```json
/// {
///   "purpose": "REGISTER",
///   "phone": "081234567890",
///   "expires_at": "2026-12-21T03:54:49.910",
///   "resend_available_at": "2026-12-21T03:52:49.910",
///   "debug_otp": "123456"
/// }
/// ```
/// Waktu tanpa offset = UTC.
/// `debug_otp` hanya ada di development (`OTP_DEBUG_RETURN_CODE=true`).
class OtpGenerateResponseModel {
  /// Jeda kirim ulang bila `resend_available_at` tidak ada.
  static const resendCooldown = Duration(seconds: 60);

  final String purpose;
  final DateTime? expiresAt;
  final DateTime? resendAvailableAt;
  final String? debugOtp;

  const OtpGenerateResponseModel({
    required this.purpose,
    this.expiresAt,
    this.resendAvailableAt,
    this.debugOtp,
  });

  factory OtpGenerateResponseModel.fromJson(Map<String, dynamic> json) {
    return OtpGenerateResponseModel(
      purpose: json['purpose'] as String? ?? '',
      expiresAt: DateConverter.parseServer(json['expires_at'] as String?),
      resendAvailableAt: DateConverter.parseServer(json['resend_available_at'] as String?),
      debugOtp: json['debug_otp'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'purpose': purpose,
        'expires_at': expiresAt?.toUtc().toIso8601String(),
        'resend_available_at': resendAvailableAt?.toUtc().toIso8601String(),
        'debug_otp': debugOtp,
      };

  /// Backend tidak memakai `verification_id`: OTP diverifikasi dengan nomor
  /// HP, jadi [phone] dipakai sebagai id tantangan.
  OtpChallenge toEntity(String phone) {
    final now = DateTime.now();
    final remaining = expiresAt?.difference(now);
    final cooldown = resendAvailableAt?.difference(now);
    return OtpChallenge(
      verificationId: phone,
      maskedDestination: maskPhone(phone),
      expiresIn: remaining == null || remaining.isNegative ? const Duration(minutes: 5) : remaining,
      resendCooldown: cooldown == null || cooldown.isNegative ? resendCooldown : cooldown,
    );
  }

  /// `081234567889` → `08******7889`.
  static String maskPhone(String phone) {
    if (phone.length <= 6) return phone;
    return '${phone.substring(0, 2)}${'*' * (phone.length - 6)}${phone.substring(phone.length - 4)}';
  }
}
