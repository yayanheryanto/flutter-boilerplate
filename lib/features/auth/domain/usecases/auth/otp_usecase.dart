import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/auth/domain/entities/registered_user.dart';
import 'package:emas/features/auth/domain/entities/otp_challenge.dart';
import 'package:emas/features/auth/domain/repositories/auth_repository.dart';
import 'package:emas/features/auth/domain/usecases/auth/register_usecase.dart';

class RequestOtpParams extends Equatable {
  final String phone;

  const RequestOtpParams({required this.phone});

  @override
  List<Object?> get props => [phone];
}

/// Meminta OTP register dikirim ke nomor HP (setelah pendaftaran berhasil).
@injectable
class RequestOtpUseCase extends UseCase<OtpChallenge, RequestOtpParams> {
  final AuthRepository _repository;

  RequestOtpUseCase(this._repository);

  @override
  Future<Either<AppFailure, OtpChallenge>> call(RequestOtpParams params) {
    return _repository.requestOtp(phone: normalizePhone(params.phone));
  }
}

class VerifyOtpParams extends Equatable {
  final String verificationId;
  final String code;

  const VerifyOtpParams({required this.verificationId, required this.code});

  @override
  List<Object?> get props => [verificationId, code];
}

/// Memverifikasi OTP pendaftaran; bila benar akun aktif (user lalu login).
/// [VerifyOtpParams.verificationId] = nomor HP (lihat `OtpChallenge`).
@injectable
class VerifyOtpUseCase extends UseCase<RegisteredUser, VerifyOtpParams> {
  final AuthRepository _repository;

  VerifyOtpUseCase(this._repository);

  @override
  Future<Either<AppFailure, RegisteredUser>> call(VerifyOtpParams params) {
    return _repository.verifyOtp(
      phone: normalizePhone(params.verificationId),
      code: params.code,
    );
  }
}

@injectable
class ResendOtpUseCase extends UseCase<OtpChallenge, String> {
  final AuthRepository _repository;

  ResendOtpUseCase(this._repository);

  /// [verificationId] dari [OtpChallenge] sebelumnya.
  @override
  Future<Either<AppFailure, OtpChallenge>> call(String verificationId) {
    return _repository.resendOtp(verificationId: verificationId);
  }
}
