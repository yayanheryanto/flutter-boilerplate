import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/kyc/domain/entities/kyc_submission.dart';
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
      (failure) async => emit(KycSubmitFailure(failure.message)),
      (result) async {
        // Submit berhasil = langsung terverifikasi (tidak ada status review).
        // Cache diperbarui agar dashboard tidak menunggu GET /profile.
        await _cacheKycStatus(KycStatus.verified);
        if (!isClosed) emit(KycSubmitSuccess(result));
      },
    );
  }
}
