import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:emas/features/kyc/data/datasources/kyc_endpoints.dart';
import 'package:emas/features/kyc/data/models/bank_inquiry_model.dart';
import 'package:emas/features/kyc/data/models/bank_model.dart';
import 'package:emas/features/kyc/data/models/kyc_submit_model.dart';
import 'package:emas/features/kyc/data/models/ktp_ocr_model.dart';

part 'kyc_remote_datasource.g.dart';

/// Kontrak HTTP verifikasi akun. Selama `AppConfig.useMock` aktif, dijawab
/// oleh `kyc_mock_api.dart` lewat `MockInterceptor`.
@RestApi()
abstract class KycRemoteDataSource {
  factory KycRemoteDataSource(Dio dio, {String baseUrl}) = _KycRemoteDataSource;

  @POST(KycEndpoints.ktpOcr)
  /// [HttpResponse] agar repository bisa membaca `reff_no` envelope.
  Future<HttpResponse<KtpOcrModel>> scanKtp(@Body() KtpOcrRequestModel body);

  @POST(KycEndpoints.bankInquiry)
  Future<BankInquiryModel> inquireBankAccount(@Body() BankInquiryRequestModel body);

  @GET(KycEndpoints.banks)
  Future<List<BankModel>> getBanks();

  @POST(KycEndpoints.submit)
  Future<KycSubmitModel> submit(@Body() KycSubmitRequestModel body);
}
