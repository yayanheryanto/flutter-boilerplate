/// Body `POST AuthEndpoints.requestOtp` — minta OTP register dikirim ke
/// [phone]. Lupa password memakai endpoint sendiri
/// (`AuthEndpoints.forgotPassword`).
class RequestOtpRequestModel {
  final String phone;

  const RequestOtpRequestModel({required this.phone});

  Map<String, dynamic> toJson() => {'phone': phone};
}

/// Body `POST AuthEndpoints.verifyOtp`.
class VerifyOtpRequestModel {
  final String verificationId;
  final String code;

  const VerifyOtpRequestModel({required this.verificationId, required this.code});

  Map<String, dynamic> toJson() => {
        'verification_id': verificationId,
        'code': code,
      };
}

/// Body `POST AuthEndpoints.resendOtp`.
class ResendOtpRequestModel {
  final String verificationId;

  const ResendOtpRequestModel({required this.verificationId});

  Map<String, dynamic> toJson() => {'verification_id': verificationId};
}
