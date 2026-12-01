import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_exception.dart';
import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/errors/error_mapper.dart';
import 'package:emas/core/utils/app_logger.dart';
import 'package:emas/features/kyc/data/datasources/kyc_remote_datasource.dart';
import 'package:emas/features/kyc/data/models/bank_inquiry_model.dart';
import 'package:emas/features/kyc/data/models/ktp_ocr_model.dart';
import 'package:emas/features/kyc/domain/entities/bank_account_inquiry.dart';
import 'package:emas/features/kyc/domain/kyc_error_codes.dart';
import 'package:emas/features/kyc/domain/entities/ktp_data.dart';
import 'package:emas/features/kyc/domain/repositories/kyc_repository.dart';

@LazySingleton(as: KycRepository)
class KycRepositoryImpl implements KycRepository {
  final KycRemoteDataSource _remote;

  KycRepositoryImpl(this._remote);

  @override
  Future<Either<AppFailure, KtpData>> scanKtp(String imagePath) {
    return _guard(() async {
      // Baca & encode di isolate lain agar UI tidak tersendat untuk foto besar.
      final imageBase64 = await Isolate.run(
        () async => base64Encode(await File(imagePath).readAsBytes()),
      );
      final model = await _remote.scanKtp(KtpOcrRequestModel(imageBase64: imageBase64));
      return model.toEntity();
    });
  }

  @override
  Future<Either<AppFailure, BankAccountInquiry>> inquireBankAccount({
    required String nik,
    required String bankCode,
    required String bankAccount,
  }) async {
    final result = await _guard(
      () => _remote.inquireBankAccount(
        BankInquiryRequestModel(nik: nik, bankCode: bankCode, bankAccount: bankAccount),
      ),
    );
    // HTTP 200 belum tentu berhasil: penentu hasil cek rekening adalah `rc`.
    return result.flatMap(
      (model) => model.isSuccess
          ? Right(model.toEntity())
          : Left(
              ValidationFailure(
                message: (model.rcDesc?.isNotEmpty ?? false)
                    ? model.rcDesc!
                    : 'Rekening tidak dapat diverifikasi. Periksa kembali bank dan nomor rekening.',
                code: KycErrorCodes.bankInquiryFailed,
              ),
            ),
    );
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
