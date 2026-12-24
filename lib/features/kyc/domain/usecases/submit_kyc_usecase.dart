import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/kyc/domain/entities/kyc_submission.dart';
import 'package:emas/features/kyc/domain/repositories/kyc_repository.dart';

/// Kirim semua data verifikasi akun, dari halaman Review atau ubah data di
/// Pengaturan Profil (tanpa foto KTP; NIK kosong bila backend tidak mengirim).
@injectable
class SubmitKycUseCase extends UseCase<KycSubmissionResult, KycSubmission> {
  final KycRepository _repository;

  SubmitKycUseCase(this._repository);

  @override
  Future<Either<AppFailure, KycSubmissionResult>> call(KycSubmission params) {
    final isProfileEdit = params.ktpPhotoPath == null;
    final nikMissing = isProfileEdit && params.nik.isEmpty;
    if (!nikMissing && !RegExp(r'^\d{16}$').hasMatch(params.nik)) {
      return Future.value(
        const Left(ValidationFailure(message: 'NIK tidak valid. Silakan periksa kembali data KTP.')),
      );
    }
    return _repository.submit(params);
  }
}
