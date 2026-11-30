part of 'reset_password_cubit.dart';

sealed class ResetPasswordState extends Equatable {
  const ResetPasswordState();

  @override
  List<Object?> get props => [];
}

final class ResetPasswordIdle extends ResetPasswordState {
  const ResetPasswordIdle();
}

final class ResetPasswordSubmitting extends ResetPasswordState {
  const ResetPasswordSubmitting();
}

final class ResetPasswordSuccess extends ResetPasswordState {
  const ResetPasswordSuccess();
}

final class ResetPasswordFailure extends ResetPasswordState {
  final String message;

  /// Reset token sudah tidak berlaku → user harus mengulang dari awal.
  final bool tokenExpired;

  const ResetPasswordFailure(this.message, {this.tokenExpired = false});

  @override
  List<Object?> get props => [message, tokenExpired];
}
