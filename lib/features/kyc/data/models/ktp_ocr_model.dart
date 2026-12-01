import 'package:emas/features/kyc/domain/entities/ktp_data.dart';

/// Body `POST KycEndpoints.ktpOcr`.
///
/// ```json
/// { "image_base64": "/9j/4AAQSkZJRgABAQ..." }
/// ```
/// Isi base64 murni (tanpa prefix `data:image/jpeg;base64,`), format JPEG.
class KtpOcrRequestModel {
  final String imageBase64;

  const KtpOcrRequestModel({required this.imageBase64});

  Map<String, dynamic> toJson() => {'image_base64': imageBase64};
}

/// Isi `response` dari `POST KycEndpoints.ktpOcr`.
///
/// ```json
/// {
///   "nik": "3174012345670001",
///   "name": "TESTING",
///   "gender": "LAKI-LAKI",
///   "birth_place": "JAKARTA",
///   "birth_date": "1990-01-01",
///   "occupation": "KARYAWAN SWASTA",
///   "nationality": "WNI"
/// }
/// ```
/// Field selain `nik` boleh `null` bila tidak terbaca; user mengisinya manual.
class KtpOcrModel {
  final String nik;
  final String? name;
  final String? gender;
  final String? birthPlace;
  final String? birthDate;
  final String? occupation;
  final String? nationality;

  const KtpOcrModel({
    required this.nik,
    this.name,
    this.gender,
    this.birthPlace,
    this.birthDate,
    this.occupation,
    this.nationality,
  });

  factory KtpOcrModel.fromJson(Map<String, dynamic> json) => KtpOcrModel(
        nik: json['nik'] as String,
        name: json['name'] as String?,
        gender: json['gender'] as String?,
        birthPlace: json['birth_place'] as String?,
        birthDate: json['birth_date'] as String?,
        occupation: json['occupation'] as String?,
        nationality: json['nationality'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'nik': nik,
        'name': name,
        'gender': gender,
        'birth_place': birthPlace,
        'birth_date': birthDate,
        'occupation': occupation,
        'nationality': nationality,
      };

  KtpData toEntity() => KtpData(
        nik: nik,
        name: name,
        gender: switch (gender?.toUpperCase()) {
          'LAKI-LAKI' => KtpGender.male,
          'PEREMPUAN' => KtpGender.female,
          _ => null,
        },
        birthPlace: birthPlace,
        birthDate: birthDate == null ? null : DateTime.tryParse(birthDate!),
        occupation: occupation,
        nationality: nationality,
      );
}
