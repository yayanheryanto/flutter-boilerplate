import 'package:equatable/equatable.dart';

import 'package:emas/features/kyc/domain/entities/ktp_data.dart';

/// Seluruh data verifikasi akun yang dikirim di langkah Review.
class KycSubmission extends Equatable {
  // Verifikasi KTP
  final String ktpPhotoPath;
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
  final String? provinceId;
  final String? cityId;
  final String? districtId;
  final String? villageId;
  final String postalCode;

  // Informasi Data Bank
  final String bankCode;
  final String bankName;
  final String bankAccount;
  final String bankAccountName;
  final String? bankInquiryTrxId;

  const KycSubmission({
    required this.ktpPhotoPath,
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
    required this.provinceId,
    required this.cityId,
    required this.districtId,
    required this.villageId,
    required this.postalCode,
    required this.bankCode,
    required this.bankName,
    required this.bankAccount,
    required this.bankAccountName,
    required this.bankInquiryTrxId,
  });

  @override
  List<Object?> get props => [
        ktpPhotoPath, nik, name, gender, birthPlace, birthDate, occupation, nationality,
        address, rt, rw, province, city, district, village,
        provinceId, cityId, districtId, villageId, postalCode,
        bankCode, bankName, bankAccount, bankAccountName, bankInquiryTrxId,
      ];
}

/// Hasil kirim data verifikasi.
class KycSubmissionResult extends Equatable {
  /// Nomor pengajuan dari server.
  final String submissionId;

  /// Status pengajuan, mis. `VERIFIED`.
  final String status;

  final String? message;

  const KycSubmissionResult({required this.submissionId, required this.status, this.message});

  @override
  List<Object?> get props => [submissionId, status, message];
}
