import 'package:fpdart/fpdart.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/utils/cancel_signal.dart';
import 'package:emas/features/kyc/domain/entities/bank.dart';
import 'package:emas/features/kyc/domain/entities/bank_account_inquiry.dart';
import 'package:emas/features/kyc/domain/entities/kyc_submission.dart';
import 'package:emas/features/kyc/domain/entities/ktp_data.dart';
import 'package:emas/features/kyc/domain/entities/region.dart';

abstract class KycRepository {
  /// Kirim foto e-KTP di [imagePath] (dikodekan base64) untuk dibaca OCR.
  ///
  /// Gagal dengan `code == KycErrorCodes.ktpAlreadyUsed` bila NIK sudah
  /// pernah dipakai verifikasi akun.
  ///
  /// [cancel] membatalkan upload (mis. halaman ditutup).
  Future<Either<AppFailure, KtpData>> scanKtp(String imagePath, {CancelSignal? cancel});

  /// Cek rekening [bankAccount] di bank [bankCode] atas NIK [nik].
  ///
  /// Berhasil bila HTTP 200; error HTTP (mis. 404 rekening tidak ditemukan)
  /// menjadi [AppFailure] dengan pesan dari server.
  Future<Either<AppFailure, BankAccountInquiry>> inquireBankAccount({
    required String nik,
    required String bankCode,
    required String bankAccount,
  });

  /// Daftar bank untuk cek rekening. Disimpan di memori setelah berhasil
  /// dimuat; [forceRefresh] memuat ulang dari server.
  Future<Either<AppFailure, List<Bank>>> getBanks({bool forceRefresh = false});

  /// Daftar wilayah [level]; [parentId] = id wilayah induk (kosong untuk
  /// provinsi). Disimpan di memori per induk.
  Future<Either<AppFailure, List<Region>>> getRegions(RegionLevel level, {String? parentId});

  /// Kirim semua data verifikasi. Foto KTP di [KycSubmission.ktpPhotoPath]
  /// dikirim sebagai base64.
  Future<Either<AppFailure, KycSubmissionResult>> submit(KycSubmission submission);
}
