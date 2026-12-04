/// Body `POST AuthEndpoints.requestOtp` — minta OTP register dikirim ke
/// [phone]. Lupa password memakai endpoint sendiri
/// (`AuthEndpoints.forgotPassword`).
class RequestOtpRequestModel {
  final String phone;

  const RequestOtpRequestModel({required this.phone});

  Map<String, dynamic> toJson() => {'phone': phone};
}

/// Body `POST AuthEndpoints.verifyOtp` & `AuthEndpoints.verifyResetOtp`.
class VerifyOtpRequestModel {
  final String verificationId;
  final String otpCode;

  const VerifyOtpRequestModel({required this.verificationId, required this.otpCode});

  Map<String, dynamic> toJson() => {
        'verification_id': verificationId,
        'otp_code': otpCode,
      };
}

/// Body `POST AuthEndpoints.resendOtp`.
class ResendOtpRequestModel {
  final String verificationId;

  const ResendOtpRequestModel({required this.verificationId});

  Map<String, dynamic> toJson() => {'verification_id': verificationId};
}
