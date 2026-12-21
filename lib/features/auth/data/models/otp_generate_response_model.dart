import 'package:emas/features/auth/domain/entities/otp_challenge.dart';

/// Isi `response` dari `POST AuthEndpoints.generateOtp`.
///
/// ```json
/// {
///   "purpose": "REGISTER",
///   "expires_at": "2026-12-21T10:40:00+07:00",
///   "debug_otp": "123456"
/// }
/// ```
/// `debug_otp` hanya ada di development (`OTP_DEBUG_RETURN_CODE=true`).
class OtpGenerateResponseModel {
  /// Jeda kirim ulang dari backend (tidak dikirim di respons).
  static const resendCooldown = Duration(seconds: 60);

  final String purpose;
  final DateTime? expiresAt;
  final String? debugOtp;

  const OtpGenerateResponseModel({required this.purpose, this.expiresAt, this.debugOtp});

  factory OtpGenerateResponseModel.fromJson(Map<String, dynamic> json) {
    return OtpGenerateResponseModel(
      purpose: json['purpose'] as String? ?? '',
      expiresAt: DateTime.tryParse(json['expires_at'] as String? ?? '')?.toLocal(),
      debugOtp: json['debug_otp'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'purpose': purpose,
        'expires_at': expiresAt?.toIso8601String(),
        'debug_otp': debugOtp,
      };

  /// Backend tidak memakai `verification_id`: OTP diverifikasi dengan nomor
  /// HP, jadi [phone] dipakai sebagai id tantangan.
  OtpChallenge toEntity(String phone) {
    final remaining = expiresAt?.difference(DateTime.now());
    return OtpChallenge(
      verificationId: phone,
      maskedDestination: maskPhone(phone),
      expiresIn: remaining == null || remaining.isNegative ? const Duration(minutes: 5) : remaining,
      resendCooldown: resendCooldown,
    );
  }

  /// `081234567889` → `08******7889`.
  static String maskPhone(String phone) {
    if (phone.length <= 6) return phone;
    return '${phone.substring(0, 2)}${'*' * (phone.length - 6)}${phone.substring(phone.length - 4)}';
  }
}
