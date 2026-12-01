import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/kyc/domain/entities/ktp_data.dart';
import 'package:emas/features/kyc/domain/kyc_error_codes.dart';
import 'package:emas/features/kyc/domain/repositories/kyc_repository.dart';

/// OCR foto e-KTP; parameter = path file foto di perangkat.
@injectable
class ScanKtpUseCase extends UseCase<KtpData, String> {
  final KycRepository _repository;

  ScanKtpUseCase(this._repository);

  /// NIK e-KTP selalu 16 digit angka.
  static final RegExp _nikPattern = RegExp(r'^\d{16}$');

  @override
  Future<Either<AppFailure, KtpData>> call(String imagePath) async {
    final result = await _repository.scanKtp(imagePath);
    // NIK hasil OCR yang tidak 16 digit berarti salah baca → minta foto ulang.
    return result.flatMap(
      (data) => _nikPattern.hasMatch(data.nik)
          ? Right(data)
          : const Left(
              ValidationFailure(
                message: 'NIK pada foto KTP tidak terbaca dengan benar. Silakan foto ulang.',
                code: KycErrorCodes.ktpNotReadable,
              ),
            ),
    );
  }
}
