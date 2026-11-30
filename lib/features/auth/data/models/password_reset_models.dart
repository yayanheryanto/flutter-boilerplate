/// Body `POST AuthEndpoints.forgotPassword`.
class ForgotPasswordRequestModel {
  final String phone;

  const ForgotPasswordRequestModel({required this.phone});

  Map<String, dynamic> toJson() => {'phone': phone};
}

/// Isi `response` dari `POST AuthEndpoints.verifyResetOtp`.
///
/// ```json
/// { "reset_token": "rst_1717000000000", "expires_in": 600 }
/// ```
class ResetTokenModel {
  final String resetToken;
  final int expiresIn;

  const ResetTokenModel({required this.resetToken, required this.expiresIn});

  factory ResetTokenModel.fromJson(Map<String, dynamic> json) => ResetTokenModel(
        resetToken: json['reset_token'] as String,
        expiresIn: (json['expires_in'] as num?)?.toInt() ?? 600,
      );

  Map<String, dynamic> toJson() => {
        'reset_token': resetToken,
        'expires_in': expiresIn,
      };
}

/// Body `POST AuthEndpoints.resetPassword`.
class ResetPasswordRequestModel {
  final String resetToken;
  final String password;
  final String passwordConfirmation;

  const ResetPasswordRequestModel({
    required this.resetToken,
    required this.password,
    required this.passwordConfirmation,
  });

  Map<String, dynamic> toJson() => {
        'reset_token': resetToken,
        'password': password,
        'password_confirmation': passwordConfirmation,
      };
}
