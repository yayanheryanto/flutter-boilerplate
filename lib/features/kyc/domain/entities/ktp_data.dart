import 'package:equatable/equatable.dart';

enum KtpGender { male, female }

/// Hasil OCR e-KTP. [nik] selalu ada; field lain bisa kosong bila tidak
/// terbaca dan diisi user secara manual.
class KtpData extends Equatable {
  final String nik;
  final String? name;
  final KtpGender? gender;
  final String? birthPlace;
  final DateTime? birthDate;
  final String? occupation;

  /// `WNI` / `WNA`.
  final String? nationality;

  const KtpData({
    required this.nik,
    this.name,
    this.gender,
    this.birthPlace,
    this.birthDate,
    this.occupation,
    this.nationality,
  });

  @override
  List<Object?> get props => [nik, name, gender, birthPlace, birthDate, occupation, nationality];
}
