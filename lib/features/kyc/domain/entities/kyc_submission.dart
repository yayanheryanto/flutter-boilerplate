import 'package:equatable/equatable.dart';

import 'package:emas/features/kyc/domain/entities/ktp_data.dart';

/// Seluruh data verifikasi akun yang dikirim di langkah Review.
class KycSubmission extends Equatable {
  // Verifikasi KTP
  final String ktpPhotoPath;
  final String? ocrReffNo;
  final String nik;
  final String name;
  final KtpGender? gender;
  final String birthPlace;
  final DateTime? birthDate;
  final String occupation;
  final String? nationality;

  // Informasi Alamat
  final String address;
  final String rt;
  final String rw;
  final String? province;
  final String? city;
  final String? district;
  final String? village;

  // Informasi Data Bank
  final String bankCode;
  final String bankName;
  final String bankAccount;
  final String bankAccountName;
  final String? bankInquiryTrxId;

  const KycSubmission({
    required this.ktpPhotoPath,
    required this.ocrReffNo,
    required this.nik,
    required this.name,
    required this.gender,
    required this.birthPlace,
    required this.birthDate,
    required this.occupation,
    required this.nationality,
    required this.address,
    required this.rt,
    required this.rw,
    required this.province,
    required this.city,
    required this.district,
    required this.village,
    required this.bankCode,
    required this.bankName,
    required this.bankAccount,
    required this.bankAccountName,
    required this.bankInquiryTrxId,
  });

  @override
  List<Object?> get props => [
        ktpPhotoPath, ocrReffNo, nik, name, gender, birthPlace, birthDate, occupation, nationality,
        address, rt, rw, province, city, district, village,
        bankCode, bankName, bankAccount, bankAccountName, bankInquiryTrxId,
      ];
}

/// Hasil kirim data verifikasi.
class KycSubmissionResult extends Equatable {
  /// Nomor pengajuan dari server.
  final String submissionId;

  /// Status pengajuan, mis. `WAITING_VERIFICATION`.
  final String status;

  final String? message;

  const KycSubmissionResult({required this.submissionId, required this.status, this.message});

  @override
  List<Object?> get props => [submissionId, status, message];
}
