import 'package:equatable/equatable.dart';

import 'package:emas/features/kyc/domain/entities/ktp_data.dart';

/// Seluruh data verifikasi akun yang dikirim di langkah Review.
class KycSubmission extends Equatable {
  /// Data tersimpan sebelum diubah (ubah data dari Pengaturan Profil). Bila
  /// diisi, hanya field yang nilainya berbeda yang dikirim. Tidak ikut [props].
  final KycSubmission? previous;

  // Verifikasi KTP
  /// `null` = foto tidak dikirim (ubah data dari Pengaturan Profil).
  final String? ktpPhotoPath;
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
  /// `id` wilayah dari endpoint wilayah (`/profile/provinces` dst.) (nama tidak dikirim).
  final String? provinceId;
  final String? cityId;
  final String? districtId;
  final String? villageId;

  // Informasi Data Bank
  /// `id` bank dari `GET /master/banks`.
  final String bankId;
  final String bankAccount;
  final String bankAccountName;

  const KycSubmission({
    this.previous,
    this.ktpPhotoPath,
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
    required this.provinceId,
    required this.cityId,
    required this.districtId,
    required this.villageId,
    required this.bankId,
    required this.bankAccount,
    required this.bankAccountName,
  });

  @override
  List<Object?> get props => [
        ktpPhotoPath, nik, name, gender, birthPlace, birthDate, occupation, nationality,
        address, rt, rw,
        provinceId, cityId, districtId, villageId,
        bankId, bankAccount, bankAccountName,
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
