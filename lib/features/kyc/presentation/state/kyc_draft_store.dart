import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/kyc/domain/entities/bank.dart';
import 'package:emas/features/kyc/domain/entities/bank_account_inquiry.dart';
import 'package:emas/features/kyc/domain/entities/ktp_data.dart';

/// Data sementara selama alur verifikasi akun, dibagi antar halaman KYC dan
/// ditampilkan di halaman Review.
///
/// Urutan pengisian:
/// 1. Verifikasi KTP → [ktp] (hasil OCR mentah), [ktpPhotoPath], [identity]
/// 2. Informasi Alamat → [address] (awalnya dari [ktp])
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
  final String? province;
  final String? city;
  final String? district;
  final String? village;

  const KycAddressForm({
    required this.address,
    required this.rt,
    required this.rw,
    required this.province,
    required this.city,
    required this.district,
    required this.village,
  });

  @override
  List<Object?> get props => [address, rt, rw, province, city, district, village];
}

/// Isian halaman Informasi Data Bank + hasil cek rekening.
class KycBankForm extends Equatable {
  final Bank bank;
  final String accountNumber;

  /// Nama pemilik rekening: dari cek rekening, atau diisi manual bila bank
  /// tidak mewajibkan cek rekening ([Bank.requiresAccountCheck] `false`).
  final String accountHolder;

  /// Hasil cek rekening; `null` bila bank tidak mewajibkan cek rekening.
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
