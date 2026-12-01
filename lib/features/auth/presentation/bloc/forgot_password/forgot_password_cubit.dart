import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/auth/domain/auth_error_codes.dart';
import 'package:emas/features/auth/domain/entities/otp_challenge.dart';
import 'package:emas/features/auth/domain/usecases/auth/forgot_password_usecase.dart';

part 'forgot_password_state.dart';

/// Langkah 1 lupa password: kirim OTP reset ke nomor HP.
///
/// Berhasil → [ForgotPasswordOtpSent] berisi challenge; halaman lalu
/// membuka OTP dengan `verificationId` dari challenge tersebut.
@injectable
class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  final ForgotPasswordUseCase _forgotPassword;

  ForgotPasswordCubit(this._forgotPassword) : super(const ForgotPasswordIdle());

  Future<void> submit(String phone) async {
    if (state is ForgotPasswordSubmitting) return;
    emit(const ForgotPasswordSubmitting());

    final result = await _forgotPassword(phone);
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        ForgotPasswordFailure(
          failure.code == AuthErrorCodes.phoneNotRegistered
              ? 'Nomor ponsel tidak terdaftar!'
              : failure.message,
        ),
      ),
      (challenge) => emit(ForgotPasswordOtpSent(phone: phone, challenge: challenge)),
    );
  }
}
