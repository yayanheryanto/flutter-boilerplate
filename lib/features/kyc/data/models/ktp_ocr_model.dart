import 'package:emas/features/kyc/domain/entities/ktp_data.dart';

/// Body `POST KycEndpoints.ktpOcr`.
///
/// ```json
/// {
///   "device_id": "8cdd4557-6ffb-49a6-a29c-e1bfe9570e95",
///   "image_base64": "/9j/4AAQSkZJRgABAQ..."
/// }
/// ```
/// `device_id` sama dengan yang dikirim saat login. `image_base64` murni (tanpa prefix `data:image/jpeg;base64,`), format JPEG.
class KtpOcrRequestModel {
  final String deviceId;
  final String imageBase64;

  const KtpOcrRequestModel({required this.deviceId, required this.imageBase64});

  Map<String, dynamic> toJson() => {
        'device_id': deviceId,
        'image_base64': imageBase64,
      };
}

/// Isi `response` dari `POST KycEndpoints.ktpOcr`.
///
/// ```json
/// {
///   "nik": "3174015503950001",
///   "full_name": "JOHN DOE",
///   "birth_place": "JAKARTA",
///   "birth_date": "1995-03-15",
///   "gender": "L",
///   "blood_type": null,
///   "full_address": "JL. CONTOH NO 1",
///   "rt": "001",
///   "rw": "010",
///   "kelurahan": "KARET",
///   "kecamatan": "SETIABUDI",
///   "religion": "ISLAM",
///   "marital_status": "KAWIN",
///   "occupation": "KARYAWAN SWASTA",
///   "citizenship": "WNI",
///   "valid_until": "SEUMUR HIDUP"
/// }
/// ```
/// `birth_date` berformat `YYYY-MM-DD`, `gender` `L` / `P`. Field yang tidak
/// terbaca boleh `null`; user mengisinya manual, kecuali `nik` (kosong →
/// diminta foto ulang). `blood_type` & `valid_until` tidak dipakai aplikasi.
class KtpOcrModel {
  final String nik;
  final String? fullName;
  final String? birthPlace;
  final String? birthDate;
  final String? gender;
  final String? fullAddress;
  final String? rt;
  final String? rw;
  final String? kelurahan;
  final String? kecamatan;
  final String? religion;
  final String? maritalStatus;
  final String? occupation;
  final String? citizenship;

  const KtpOcrModel({
    required this.nik,
    this.fullName,
    this.birthPlace,
    this.birthDate,
    this.gender,
    this.fullAddress,
    this.rt,
    this.rw,
    this.kelurahan,
    this.kecamatan,
    this.religion,
    this.maritalStatus,
    this.occupation,
    this.citizenship,
  });

  factory KtpOcrModel.fromJson(Map<String, dynamic> json) => KtpOcrModel(
        nik: (json['nik'] as String? ?? '').trim(),
        fullName: json['full_name'] as String?,
        birthPlace: json['birth_place'] as String?,
        birthDate: json['birth_date'] as String?,
        gender: json['gender'] as String?,
        fullAddress: json['full_address'] as String?,
        rt: json['rt'] as String?,
        rw: json['rw'] as String?,
        kelurahan: json['kelurahan'] as String?,
        kecamatan: json['kecamatan'] as String?,
        religion: json['religion'] as String?,
        maritalStatus: json['marital_status'] as String?,
        occupation: json['occupation'] as String?,
        citizenship: json['citizenship'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'nik': nik,
        'full_name': fullName,
        'birth_place': birthPlace,
        'birth_date': birthDate,
        'gender': gender,
        'full_address': fullAddress,
        'rt': rt,
        'rw': rw,
        'kelurahan': kelurahan,
        'kecamatan': kecamatan,
        'religion': religion,
        'marital_status': maritalStatus,
        'occupation': occupation,
        'citizenship': citizenship,
      };

  /// `YYYY-MM-DD` → [DateTime]; format lain / tidak valid → `null`.
  static DateTime? _parseBirthDate(String? value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value?.trim() ?? '');
    if (match == null) return null;
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final date = DateTime(year, month, day);
    // Tolak tanggal yang "meluber" (mis. 1995-02-31 → 3 Maret).
    return date.day == day && date.month == month ? date : null;
  }

  KtpData toEntity() => KtpData(
        nik: nik,
        name: fullName,
        gender: switch (gender?.trim().toUpperCase()) {
          'L' => KtpGender.male,
          'P' => KtpGender.female,
          _ => null,
        },
        birthPlace: birthPlace,
        birthDate: _parseBirthDate(birthDate),
        address: fullAddress,
        rt: rt,
        rw: rw,
        village: kelurahan,
        district: kecamatan,
        religion: religion,
        maritalStatus: maritalStatus,
        occupation: occupation,
        nationality: citizenship?.trim().toUpperCase(),
      );
}
