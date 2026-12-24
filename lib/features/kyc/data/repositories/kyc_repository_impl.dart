import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_exception.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/errors/error_mapper.dart';
import 'package:emas/core/services/device_id_service.dart';
import 'package:emas/core/utils/app_logger.dart';
import 'package:emas/core/utils/cancel_signal.dart';
import 'package:emas/features/kyc/data/datasources/kyc_remote_datasource.dart';
import 'package:emas/features/kyc/data/models/bank_inquiry_model.dart';
import 'package:emas/features/kyc/data/models/kyc_submit_model.dart';
import 'package:emas/features/kyc/data/models/ktp_ocr_model.dart';
import 'package:emas/features/kyc/domain/entities/bank.dart';
import 'package:emas/features/kyc/domain/entities/bank_account_inquiry.dart';
import 'package:emas/features/kyc/domain/entities/kyc_submission.dart';
import 'package:emas/features/kyc/domain/entities/ktp_data.dart';
import 'package:emas/features/kyc/domain/entities/region.dart';
import 'package:emas/features/kyc/domain/repositories/kyc_repository.dart';

@LazySingleton(as: KycRepository)
class KycRepositoryImpl implements KycRepository {
  final KycRemoteDataSource _remote;
  final DeviceIdService _deviceIdService;

  KycRepositoryImpl(this._remote, this._deviceIdService);

  /// Daftar bank jarang berubah; cukup dimuat sekali per sesi aplikasi.
  List<Bank>? _banks;

  /// Baca & encode foto di isolate lain agar UI tidak tersendat untuk foto besar.
  static Future<String> _encodeFile(String path) =>
      Isolate.run(() async => base64Encode(await File(path).readAsBytes()));

  @override
  Future<Either<AppFailure, KtpData>> scanKtp(String imagePath, {CancelSignal? cancel}) {
    return _guard(() async {
      final deviceId = await _deviceIdService.getDeviceId();
      final imageBase64 = await _encodeFile(imagePath);
      final cancelToken = CancelToken();
      cancel?.onCancel(cancelToken.cancel);
      final model = await _remote.scanKtp(
        KtpOcrRequestModel(deviceId: deviceId, imageBase64: imageBase64),
        cancelToken: cancelToken,
      );
      return model.toEntity();
    });
  }

  @override
  Future<Either<AppFailure, BankAccountInquiry>> inquireBankAccount({
    required String nik,
    required String bankCode,
    required String bankAccount,
  }) async {
    // Sukses/gagal mengikuti HTTP status (error ditangani _guard).
    final result = await _guard(
      () => _remote.inquireBankAccount(
        BankInquiryRequestModel(nik: nik, bankCode: bankCode, bankAccount: bankAccount),
      ),
    );
    return result.map((model) => model.toEntity());
  }

  @override
  Future<Either<AppFailure, List<Bank>>> getBanks({bool forceRefresh = false}) async {
    final cached = _banks;
    if (cached != null && !forceRefresh) return Right(cached);

    final result = await _guard(() async {
      final models = await _remote.getBanks();
      return List<Bank>.unmodifiable(
        models.map((m) => m.toEntity()).where((b) => b.id.isNotEmpty),
      );
    });
    result.fold((_) {}, (banks) => _banks = banks);
    return result;
  }

  /// Cache wilayah per `level/parentId` (data jarang berubah).
  final Map<String, List<Region>> _regions = {};

  @override
  Future<Either<AppFailure, List<Region>>> getRegions(RegionLevel level, {String? parentId}) async {
    final key = '${level.name}/${parentId ?? ''}';
    final cached = _regions[key];
    if (cached != null) return Right(cached);

    final result = await _guard(() async {
      final parent = parentId ?? '';
      final models = await switch (level) {
        RegionLevel.province => _remote.getProvinces(),
        RegionLevel.city => _remote.getCities(parent),
        RegionLevel.district => _remote.getDistricts(parent),
        RegionLevel.village => _remote.getVillages(parent),
      };
      return List<Region>.unmodifiable(
        models.map((m) => m.toEntity()).where((r) => r.id.isNotEmpty && r.name.isNotEmpty),
      );
    });
    result.fold((_) {}, (regions) => _regions[key] = regions);
    return result;
  }

  @override
  Future<Either<AppFailure, KycSubmissionResult>> submit(KycSubmission submission) {
    return _guard(() async {
      final photoPath = submission.ktpPhotoPath;
      final ktpImageBase64 = photoPath == null ? null : await _encodeFile(photoPath);
      final model = await _remote.submit(
        KycSubmitRequestModel.fromEntity(submission, ktpImageBase64: ktpImageBase64),
      );
      return model.toEntity();
    });
  }

  Future<Either<AppFailure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on DioException catch (e) {
      return Left(ErrorMapper.mapDioException(e));
    } on AppException catch (e) {
      return Left(ErrorMapper.mapException(e));
    } on FileSystemException catch (e, st) {
      AppLogger.e('Gagal membaca foto KTP', tag: 'KycRepository', error: e, stackTrace: st);
      return const Left(UnknownFailure(message: 'Foto KTP tidak dapat dibaca, silakan foto ulang'));
    } catch (e, st) {
      AppLogger.e('Unexpected error', tag: 'KycRepository', error: e, stackTrace: st);
      return const Left(UnknownFailure());
    }
  }
}
