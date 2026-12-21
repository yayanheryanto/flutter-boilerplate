/// Body `POST AuthEndpoints.generateOtp` — minta OTP register dikirim ke
/// [phone] (juga untuk kirim ulang). Lupa password memakai endpoint sendiri
/// (`AuthEndpoints.forgotPassword`).
class RequestOtpRequestModel {
  final String phone;

  const RequestOtpRequestModel({required this.phone});

  Map<String, dynamic> toJson() => {'phone': phone};
}

/// Body `POST AuthEndpoints.verifyOtp` (OTP registrasi).
class VerifyRegisterOtpRequestModel {
  final String phone;
  final String code;

  const VerifyRegisterOtpRequestModel({required this.phone, required this.code});

  Map<String, dynamic> toJson() => {'phone': phone, 'code': code};
}

/// Body `POST AuthEndpoints.verifyResetOtp` (lupa password, mock).
class VerifyOtpRequestModel {
  final String verificationId;
  final String otpCode;

  const VerifyOtpRequestModel({required this.verificationId, required this.otpCode});

  Map<String, dynamic> toJson() => {
        'verification_id': verificationId,
        'otp_code': otpCode,
      };
}

/// Body `POST AuthEndpoints.resendOtp` (lupa password, mock).
class ResendOtpRequestModel {
  final String verificationId;

  const ResendOtpRequestModel({required this.verificationId});

  Map<String, dynamic> toJson() => {'verification_id': verificationId};
}
