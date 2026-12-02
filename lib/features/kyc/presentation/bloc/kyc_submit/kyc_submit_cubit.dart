import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/kyc/domain/entities/kyc_submission.dart';
import 'package:emas/features/kyc/domain/kyc_error_codes.dart';
import 'package:emas/features/kyc/domain/usecases/submit_kyc_usecase.dart';

part 'kyc_submit_state.dart';

/// Kirim data verifikasi akun dari halaman Review.
@injectable
class KycSubmitCubit extends Cubit<KycSubmitState> {
  final SubmitKycUseCase _submit;

  KycSubmitCubit(this._submit) : super(const KycSubmitIdle());

  Future<void> submit(KycSubmission submission) async {
    if (state is KycSubmitInProgress) return;
    emit(const KycSubmitInProgress());
    final result = await _submit(submission);
    if (isClosed) return;
    result.fold(
      (failure) => emit(KycSubmitFailure(KycErrorCodes.messageOf(failure.code, failure.message))),
      (result) => emit(KycSubmitSuccess(result)),
    );
  }
}
