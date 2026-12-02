import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/kyc/domain/entities/kyc_submission.dart';
import 'package:emas/features/kyc/domain/kyc_error_codes.dart';
import 'package:emas/features/kyc/domain/usecases/submit_kyc_usecase.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';
import 'package:emas/features/profile/domain/usecases/get_profile_usecase.dart';

part 'kyc_submit_state.dart';

/// Kirim data verifikasi akun dari halaman Review.
@injectable
class KycSubmitCubit extends Cubit<KycSubmitState> {
  final SubmitKycUseCase _submit;
  final CacheKycStatusUseCase _cacheKycStatus;

  KycSubmitCubit(this._submit, this._cacheKycStatus) : super(const KycSubmitIdle());

  Future<void> submit(KycSubmission submission) async {
    if (state is KycSubmitInProgress) return;
    emit(const KycSubmitInProgress());
    final result = await _submit(submission);
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(KycSubmitFailure(KycErrorCodes.messageOf(failure.code, failure.message))),
      (result) async {
        // Dashboard langsung menampilkan "sedang diproses" tanpa menunggu
        // GET /profile berikutnya.
        await _cacheKycStatus(KycStatus.pending);
        if (!isClosed) emit(KycSubmitSuccess(result));
      },
    );
  }
}
