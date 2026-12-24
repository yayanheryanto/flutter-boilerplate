import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:emas/core/network/interceptors/upload_timeout_interceptor.dart';
import 'package:emas/features/kyc/data/datasources/kyc_endpoints.dart';
import 'package:emas/features/kyc/data/models/bank_inquiry_model.dart';
import 'package:emas/features/kyc/data/models/bank_model.dart';
import 'package:emas/features/kyc/data/models/kyc_submit_model.dart';
import 'package:emas/features/kyc/data/models/ktp_ocr_model.dart';
import 'package:emas/features/kyc/data/models/region_model.dart';

part 'kyc_remote_datasource.g.dart';

/// Kontrak HTTP verifikasi akun. OCR KTP, wilayah & submit ke backend asli;
/// cek rekening & daftar bank dijawab `kyc_mock_api.dart` lewat `MockInterceptor` selama
/// `AppConfig.useMock` aktif.
@RestApi()
abstract class KycRemoteDataSource {
  factory KycRemoteDataSource(Dio dio, {String baseUrl}) = _KycRemoteDataSource;

  /// Mengunggah foto KTP base64 → sendTimeout diperpanjang.
  @POST(KycEndpoints.ktpOcr)
  @Extra({UploadTimeoutInterceptor.key: true})
  Future<KtpOcrModel> scanKtp(
    @Body() KtpOcrRequestModel body, {
    @CancelRequest() CancelToken? cancelToken,
  });

  @POST(KycEndpoints.bankInquiry)
  Future<BankInquiryModel> inquireBankAccount(@Body() BankInquiryRequestModel body);

  @GET(KycEndpoints.banks)
  Future<List<BankModel>> getBanks();

  @GET(KycEndpoints.provinces)
  Future<List<RegionModel>> getProvinces();

  @GET(KycEndpoints.cities)
  Future<List<RegionModel>> getCities(@Query('province_id') String provinceId);

  @GET(KycEndpoints.districts)
  Future<List<RegionModel>> getDistricts(@Query('city_id') String cityId);

  @GET(KycEndpoints.subdistricts)
  Future<List<RegionModel>> getVillages(@Query('district_id') String districtId);

  /// Mengunggah foto KTP base64 → sendTimeout diperpanjang.
  @POST(KycEndpoints.submit)
  @Extra({UploadTimeoutInterceptor.key: true})
  Future<KycSubmitModel> submit(@Body() KycSubmitRequestModel body);
}
