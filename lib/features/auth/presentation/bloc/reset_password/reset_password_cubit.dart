import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/auth/domain/auth_error_codes.dart';
import 'package:emas/features/auth/domain/usecases/auth/forgot_password_usecase.dart';

part 'reset_password_state.dart';

/// Langkah terakhir lupa password: simpan password baru.
@injectable
class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  final ResetPasswordUseCase _resetPassword;

  ResetPasswordCubit(this._resetPassword) : super(const ResetPasswordIdle());

  Future<void> submit({
    required String resetToken,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (state is ResetPasswordSubmitting) return;
    emit(const ResetPasswordSubmitting());

    final result = await _resetPassword(
      ResetPasswordParams(
        resetToken: resetToken,
        password: password,
        passwordConfirmation: passwordConfirmation,
      ),
    );
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        ResetPasswordFailure(
          failure.message,
          tokenExpired: failure.code == AuthErrorCodes.resetTokenExpired,
        ),
      ),
      (_) => emit(const ResetPasswordSuccess()),
    );
  }
}
