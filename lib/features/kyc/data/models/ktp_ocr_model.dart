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
///   "reff_no": "23112101101700576203991",
///   "name": "John Doe",
///   "id": "1207816770006",
///   "pob": "PT Mega Finance",
///   "dob": "15-03-1995",
///   "gender": "PEREMPUAN",
///   "address": "PT Mega Finance",
///   "neighborhood_unit": "002",
///   "community_unit": "007",
///   "village": "UTARA",
///   "district": "YORAN BARU",
///   "religion": "ISLAM",
///   "marital_status": "BELUM KAWIN",
///   "work": "PELAJAR/MAHASISWA",
///   "city": "JAKARTA SELATAN",
///   "province": "DKI Jakarta",
///   "nationality": "WNI"
/// }
/// ```
/// `id` = NIK, `neighborhood_unit` = RT, `community_unit` = RW.
/// `dob` berformat `DD-MM-YYYY`. Field selain `id` boleh `null`
/// bila tidak terbaca; user mengisinya manual.
class KtpOcrModel {
  /// Nomor referensi hasil OCR (beda dengan `reff_no` envelope).
  final String? reffNo;
  final String id;
  final String? name;
  final String? pob;
  final String? dob;
  final String? gender;
  final String? address;

  /// `neighborhood_unit` — RT.
  final String? rt;

  /// `community_unit` — RW.
  final String? rw;
  final String? village;
  final String? district;
  final String? religion;
  final String? maritalStatus;
  final String? work;
  final String? city;
  final String? province;
  final String? nationality;

  const KtpOcrModel({
    required this.id,
    this.reffNo,
    this.name,
    this.pob,
    this.dob,
    this.gender,
    this.address,
    this.rt,
    this.rw,
    this.village,
    this.district,
    this.religion,
    this.maritalStatus,
    this.work,
    this.city,
    this.province,
    this.nationality,
  });

  factory KtpOcrModel.fromJson(Map<String, dynamic> json) => KtpOcrModel(
        reffNo: json['reff_no'] as String?,
        id: json['id'] as String,
        name: json['name'] as String?,
        pob: json['pob'] as String?,
        dob: json['dob'] as String?,
        gender: json['gender'] as String?,
        address: json['address'] as String?,
        rt: json['neighborhood_unit'] as String?,
        rw: json['community_unit'] as String?,
        village: json['village'] as String?,
        district: json['district'] as String?,
        religion: json['religion'] as String?,
        maritalStatus: json['marital_status'] as String?,
        work: json['work'] as String?,
        city: json['city'] as String?,
        province: json['province'] as String?,
        nationality: json['nationality'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'reff_no': reffNo,
        'name': name,
        'id': id,
        'pob': pob,
        'dob': dob,
        'gender': gender,
        'address': address,
        'neighborhood_unit': rt,
        'community_unit': rw,
        'village': village,
        'district': district,
        'religion': religion,
        'marital_status': maritalStatus,
        'work': work,
        'city': city,
        'province': province,
        'nationality': nationality,
      };

  /// `DD-MM-YYYY` → [DateTime]; format lain / tidak valid → `null`.
  static DateTime? _parseDob(String? value) {
    final match = RegExp(r'^(\d{2})-(\d{2})-(\d{4})$').firstMatch(value?.trim() ?? '');
    if (match == null) return null;
    final day = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final year = int.parse(match.group(3)!);
    final date = DateTime(year, month, day);
    // Tolak tanggal yang "meluber" (mis. 31-02-1995 → 3 Maret).
    return date.day == day && date.month == month ? date : null;
  }

  KtpData toEntity() => KtpData(
        reffNo: reffNo,
        nik: id,
        name: name,
        gender: switch (gender?.trim().toUpperCase()) {
          'LAKI-LAKI' => KtpGender.male,
          'PEREMPUAN' => KtpGender.female,
          _ => null,
        },
        birthPlace: pob,
        birthDate: _parseDob(dob),
        address: address,
        rt: rt,
        rw: rw,
        village: village,
        district: district,
        city: city,
        province: province,
        religion: religion,
        maritalStatus: maritalStatus,
        occupation: work,
        nationality: nationality,
      );
}
