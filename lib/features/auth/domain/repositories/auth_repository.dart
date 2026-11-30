import 'package:fpdart/fpdart.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/auth/domain/entities/auth_entity.dart';
import 'package:emas/features/auth/domain/entities/otp_challenge.dart';
import 'package:emas/features/auth/domain/entities/otp_purpose.dart';
import 'package:emas/features/auth/domain/entities/registered_user.dart';

abstract class AuthRepository {
  /// Login dengan nomor HP & password. Berhasil → sesi disimpan.
  ///
  /// Gagal dengan `code == AuthErrorCodes.accountNotVerified` (HTTP 403)
  /// berarti nomor belum diverifikasi OTP.
  Future<Either<AppFailure, AuthEntity>> login({
    required String phone,
    required String password,
  });

  /// Mendaftarkan akun baru. Akun belum aktif sampai nomor HP
  /// diverifikasi: lanjutkan dengan [requestOtp] lalu [verifyOtp].
  Future<Either<AppFailure, RegisteredUser>> register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String passwordConfirmation,
    required bool termsAccepted,
  });

  /// Meminta server mengirim OTP ke [phone] untuk [purpose].
  Future<Either<AppFailure, OtpChallenge>> requestOtp({
    required String phone,
    required OtpPurpose purpose,
  });

  /// Memverifikasi OTP. Bila benar, sesi login disimpan dan dikembalikan.
  Future<Either<AppFailure, AuthEntity>> verifyOtp({
    required String verificationId,
    required String code,
  });

  /// Meminta OTP baru untuk sesi verifikasi yang sama.
  Future<Either<AppFailure, OtpChallenge>> resendOtp({
    required String verificationId,
  });

  Future<Either<AppFailure, Unit>> logout();

  Future<Either<AppFailure, AuthEntity>> refreshToken();

  Future<Either<AppFailure, AuthEntity?>> getCachedAuth();

  // ── Lupa password ──────────────────────────────────────────────────────────
  // Alur: [forgotPassword] → [resendOtp] (opsional) → [verifyResetOtp] →
  // [resetPassword].

  /// Mengirim OTP reset ke [phone]. Gagal 404 bila nomor belum terdaftar.
  Future<Either<AppFailure, OtpChallenge>> forgotPassword({required String phone});

  /// Memverifikasi OTP reset. Benar → `reset_token` sekali pakai.
  Future<Either<AppFailure, String>> verifyResetOtp({
    required String verificationId,
    required String code,
  });

  /// Menyimpan password baru. Gagal dengan
  /// `code == AuthErrorCodes.resetTokenExpired` bila token tidak berlaku lagi.
  Future<Either<AppFailure, Unit>> resetPassword({
    required String resetToken,
    required String password,
    required String passwordConfirmation,
  });
}
