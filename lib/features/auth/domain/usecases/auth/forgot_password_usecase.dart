import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/auth/domain/entities/otp_challenge.dart';
import 'package:emas/features/auth/domain/repositories/auth_repository.dart';
import 'package:emas/features/auth/domain/usecases/auth/otp_usecase.dart';
import 'package:emas/features/auth/domain/usecases/auth/register_usecase.dart';

// Alur lupa password:
// 1. [ForgotPasswordUseCase]  → OTP dikirim ke nomor HP
// 2. [VerifyResetOtpUseCase]  → OTP benar, dapat reset token
// 3. [ResetPasswordUseCase]   → password baru disimpan, user login ulang
// Kirim ulang OTP memakai `ResendOtpUseCase` (sesi verifikasi yang sama).

/// Mengirim OTP reset password ke nomor HP terdaftar.
@injectable
class ForgotPasswordUseCase extends UseCase<OtpChallenge, String> {
  final AuthRepository _repository;

  ForgotPasswordUseCase(this._repository);

  /// [phone] boleh berformat `+62…`/`62…`; dinormalisasi ke `08…`.
  @override
  Future<Either<AppFailure, OtpChallenge>> call(String phone) {
    return _repository.forgotPassword(phone: normalizePhone(phone));
  }
}

/// Memverifikasi OTP reset; hasilnya reset token sekali pakai.
@injectable
class VerifyResetOtpUseCase extends UseCase<String, VerifyOtpParams> {
  final AuthRepository _repository;

  VerifyResetOtpUseCase(this._repository);

  @override
  Future<Either<AppFailure, String>> call(VerifyOtpParams params) {
    return _repository.verifyResetOtp(
      verificationId: params.verificationId,
      code: params.code,
    );
  }
}

class ResetPasswordParams extends Equatable {
  final String resetToken;
  final String password;
  final String passwordConfirmation;

  const ResetPasswordParams({
    required this.resetToken,
    required this.password,
    required this.passwordConfirmation,
  });

  @override
  List<Object?> get props => [resetToken, password, passwordConfirmation];
}

/// Menyimpan password baru memakai reset token.
@injectable
class ResetPasswordUseCase extends UseCase<Unit, ResetPasswordParams> {
  final AuthRepository _repository;

  ResetPasswordUseCase(this._repository);

  @override
  Future<Either<AppFailure, Unit>> call(ResetPasswordParams params) {
    return _repository.resetPassword(
      resetToken: params.resetToken,
      password: params.password,
      passwordConfirmation: params.passwordConfirmation,
    );
  }
}
