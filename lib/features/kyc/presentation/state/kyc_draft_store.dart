import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/kyc/domain/entities/bank.dart';
import 'package:emas/features/kyc/domain/entities/bank_account_inquiry.dart';
import 'package:emas/features/kyc/domain/entities/ktp_data.dart';
import 'package:emas/features/kyc/domain/entities/region.dart';

/// Data sementara selama alur verifikasi akun, dibagi antar halaman KYC dan
/// ditampilkan di halaman Review.
///
/// Urutan pengisian:
/// 1. Verifikasi KTP → [ktp] (hasil OCR mentah), [ktpPhotoPath], [identity]
/// 2. Informasi Alamat → [address] (diisi user; tidak diambil dari OCR)
/// 3. Informasi Data Bank → [bank]
///
/// Disimpan di memori saja (hilang saat aplikasi ditutup); [clear] dipanggil
/// setelah verifikasi dikirim.
@lazySingleton
class KycDraftStore {
  KtpData? ktp;
  String? ktpPhotoPath;
  KycIdentityForm? identity;
  KycAddressForm? address;
  KycBankForm? bank;

  /// NIK untuk request berikutnya (cek rekening, submit).
  String? get nik => identity?.nik ?? ktp?.nik;

  void clear() {
    ktp = null;
    ktpPhotoPath = null;
    identity = null;
    address = null;
    bank = null;
  }
}

/// Isian halaman Verifikasi KTP (bisa berbeda dari OCR bila diedit user).
class KycIdentityForm extends Equatable {
  final String nik;
  final String name;
  final KtpGender? gender;
  final String birthPlace;
  final DateTime? birthDate;
  final String occupation;
  final String? nationality;

  const KycIdentityForm({
    required this.nik,
    required this.name,
    required this.gender,
    required this.birthPlace,
    required this.birthDate,
    required this.occupation,
    required this.nationality,
  });

  @override
  List<Object?> get props => [nik, name, gender, birthPlace, birthDate, occupation, nationality];
}

/// Isian halaman Informasi Alamat.
class KycAddressForm extends Equatable {
  final String address;
  final String rt;
  final String rw;
  final Region? province;
  final Region? city;
  final Region? district;
  final Region? village;
  final String postalCode;

  const KycAddressForm({
    required this.address,
    required this.rt,
    required this.rw,
    required this.province,
    required this.city,
    required this.district,
    required this.village,
    required this.postalCode,
  });

  @override
  List<Object?> get props => [address, rt, rw, province, city, district, village, postalCode];
}

/// Isian halaman Informasi Data Bank + hasil cek rekening.
class KycBankForm extends Equatable {
  final Bank bank;
  final String accountNumber;

  /// Nama pemilik rekening: dari cek rekening, atau diisi manual bila cek
  /// rekening tidak diwajibkan (Remote Config `is_required_check_account_no`).
  final String accountHolder;

  /// Hasil cek rekening; `null` bila cek rekening tidak diwajibkan.
  final BankAccountInquiry? inquiry;

  const KycBankForm({
    required this.bank,
    required this.accountNumber,
    required this.accountHolder,
    this.inquiry,
  });

  String get bankCode => bank.code;
  String get bankName => bank.name;

  @override
  List<Object?> get props => [bank, accountNumber, accountHolder, inquiry];
}
