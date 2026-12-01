import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/kyc/domain/entities/ktp_data.dart';
import 'package:emas/features/kyc/domain/repositories/kyc_repository.dart';

/// OCR foto e-KTP; parameter = path file foto di perangkat.
@injectable
class ScanKtpUseCase extends UseCase<KtpData, String> {
  final KycRepository _repository;

  ScanKtpUseCase(this._repository);

  @override
  Future<Either<AppFailure, KtpData>> call(String imagePath) => _repository.scanKtp(imagePath);
}
