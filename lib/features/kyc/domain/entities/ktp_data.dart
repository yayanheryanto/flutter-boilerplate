import 'package:equatable/equatable.dart';

enum KtpGender { male, female }

/// Hasil OCR e-KTP. [nik] selalu ada; field lain bisa kosong bila tidak
/// terbaca dan diisi user secara manual.
///
/// Field alamat ([address] s.d. [province]) belum dipakai halaman
/// Verifikasi KTP; tersedia untuk mengisi halaman Informasi Alamat.
class KtpData extends Equatable {
  /// Nomor referensi hasil OCR (`reff_no` envelope respons OCR).
  final String? reffNo;
  final String nik;
  final String? name;
  final KtpGender? gender;
  final String? birthPlace;
  final DateTime? birthDate;
  final String? address;
  final String? rt;
  final String? rw;

  /// Kelurahan / desa.
  final String? village;

  /// Kecamatan.
  final String? district;

  /// Kota / kabupaten.
  final String? city;
  final String? province;
  final String? religion;
  final String? maritalStatus;
  final String? occupation;

  /// `WNI` / `WNA`.
  final String? nationality;

  const KtpData({
    required this.nik,
    this.reffNo,
    this.name,
    this.gender,
    this.birthPlace,
    this.birthDate,
    this.address,
    this.rt,
    this.rw,
    this.village,
    this.district,
    this.city,
    this.province,
    this.religion,
    this.maritalStatus,
    this.occupation,
    this.nationality,
  });

  @override
  List<Object?> get props => [
        reffNo,
        nik,
        name,
        gender,
        birthPlace,
        birthDate,
        address,
        rt,
        rw,
        village,
        district,
        city,
        province,
        religion,
        maritalStatus,
        occupation,
        nationality,
      ];
}
