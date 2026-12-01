import 'package:fpdart/fpdart.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/kyc/domain/entities/bank_account_inquiry.dart';
import 'package:emas/features/kyc/domain/entities/ktp_data.dart';

abstract class KycRepository {
  /// Kirim foto e-KTP di [imagePath] (dikodekan base64) untuk dibaca OCR.
  ///
  /// Gagal dengan `code == KycErrorCodes.ktpNotReadable` bila foto tidak
  /// terbaca; user perlu foto ulang.
  Future<Either<AppFailure, KtpData>> scanKtp(String imagePath);

  /// Cek rekening [bankAccount] di bank [bankCode] atas NIK [nik].
  ///
  /// Gagal dengan `code == KycErrorCodes.bankInquiryFailed` bila bank
  /// menolak (`rc` bukan `"00"`), pesan dari `rcdesc`.
  Future<Either<AppFailure, BankAccountInquiry>> inquireBankAccount({
    required String nik,
    required String bankCode,
    required String bankAccount,
  });
}
