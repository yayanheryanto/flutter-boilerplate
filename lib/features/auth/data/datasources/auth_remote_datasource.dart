import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:emas/features/auth/data/datasources/auth_endpoints.dart';
import 'package:emas/features/auth/data/models/auth_model.dart';
import 'package:emas/features/auth/data/models/login_request_model.dart';
import 'package:emas/features/auth/data/models/otp_challenge_model.dart';
import 'package:emas/features/auth/data/models/otp_generate_response_model.dart';
import 'package:emas/features/auth/data/models/otp_request_model.dart';
import 'package:emas/features/auth/data/models/password_reset_models.dart';
import 'package:emas/features/auth/data/models/register_request_model.dart';
import 'package:emas/features/auth/data/models/register_response_model.dart';

part 'auth_remote_datasource.g.dart';

/// Kontrak HTTP auth. Selama `AppConfig.useMock` aktif, request yang punya
/// handler di `auth_mock_api.dart` dijawab oleh `MockInterceptor`.
@RestApi()
abstract class AuthRemoteDataSource {
  factory AuthRemoteDataSource(Dio dio, {String baseUrl}) = _AuthRemoteDataSource;

  /// Login dengan nomor HP + password; berhasil → sesi (token).
  @POST(AuthEndpoints.login)
  Future<AuthModel> login(@Body() LoginRequestModel body);

  /// Mendaftarkan akun (status menunggu verifikasi nomor HP).
  @POST(AuthEndpoints.register)
  Future<RegisterResponseModel> register(@Body() RegisterRequestModel body);

  /// Kirim (atau kirim ulang) OTP registrasi ke nomor HP.
  @POST(AuthEndpoints.generateOtp)
  Future<OtpGenerateResponseModel> generateOtp(@Body() RequestOtpRequestModel body);

  /// Verifikasi OTP registrasi → akun `active` (`user_id`, `status`), tanpa token.
  @POST(AuthEndpoints.verifyOtp)
  Future<RegisterResponseModel> verifyOtp(@Body() VerifyRegisterOtpRequestModel body);

  /// Kirim ulang OTP lupa password (mock).
  @POST(AuthEndpoints.resendOtp)
  Future<OtpChallengeModel> resendOtp(@Body() ResendOtpRequestModel body);

  /// Body `{ "device_id": … }`: server mencabut sesi & token push perangkat ini.
  @POST(AuthEndpoints.logout)
  Future<void> logout(@Body() Map<String, dynamic> body);

  @POST(AuthEndpoints.refresh)
  Future<AuthModel> refreshToken(@Body() Map<String, dynamic> body);

  /// Lupa password: kirim OTP reset ke nomor HP yang terdaftar.
  @POST(AuthEndpoints.forgotPassword)
  Future<OtpChallengeModel> forgotPassword(@Body() ForgotPasswordRequestModel body);

  /// OTP reset benar → token sekali pakai untuk [resetPassword].
  @POST(AuthEndpoints.verifyResetOtp)
  Future<ResetTokenModel> verifyResetOtp(@Body() VerifyOtpRequestModel body);

  @POST(AuthEndpoints.resetPassword)
  Future<void> resetPassword(@Body() ResetPasswordRequestModel body);
}
