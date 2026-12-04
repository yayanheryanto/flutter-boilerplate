import 'package:emas/features/kyc/domain/entities/kyc_submission.dart';
import 'package:emas/features/kyc/domain/entities/ktp_data.dart';

/// Body `POST KycEndpoints.submit` — semua data verifikasi akun.
///
/// Nama & format field data KTP sama dengan respons OCR (`dob` DD-MM-YYYY,
/// `gender` LAKI-LAKI / PEREMPUAN, `neighborhood_unit` = RT,
/// `community_unit` = RW).
///
/// ```json
/// {
///   "ktp_image_base64": "/9j/4AAQ...",
///   "id": "3174015503950001",
///   "name": "John Doe",
///   "gender": "LAKI-LAKI",
///   "pob": "Jakarta",
///   "dob": "15-03-1995",
///   "work": "Karyawan Swasta",
///   "nationality": "WNI",
///   "address": "Jl. Contoh No. 1",
///   "neighborhood_unit": "002",
///   "community_unit": "007",
///   "province_id": "31",
///   "province": "DKI JAKARTA",
///   "city_id": "3171",
///   "city": "KOTA JAKARTA SELATAN",
///   "district_id": "317101",
///   "district": "SETIABUDI",
///   "village_id": "3171011001",
///   "village": "KARET",
///   "postal_code": "12920",
///   "bank_code": "009",
///   "bank_name": "BANK BNI",
///   "bank_account": "8760673566",
///   "bank_account_name": "Jane Doe",
///   "bank_inquiry_trxid": "BJC340060020230619221731"
/// }
/// ```
class KycSubmitRequestModel {
  final Map<String, dynamic> _json;

  const KycSubmitRequestModel._(this._json);

  factory KycSubmitRequestModel.fromEntity(KycSubmission s, {required String ktpImageBase64}) =>
      KycSubmitRequestModel._({
        'ktp_image_base64': ktpImageBase64,
        'id': s.nik,
        'name': s.name,
        'gender': switch (s.gender) {
          KtpGender.male => 'LAKI-LAKI',
          KtpGender.female => 'PEREMPUAN',
          null => null,
        },
        'pob': s.birthPlace,
        'dob': _formatDob(s.birthDate),
        'work': s.occupation,
        'nationality': s.nationality,
        'address': s.address,
        'neighborhood_unit': s.rt,
        'community_unit': s.rw,
        'province_id': s.provinceId,
        'province': s.province,
        'city_id': s.cityId,
        'city': s.city,
        'district_id': s.districtId,
        'district': s.district,
        'village_id': s.villageId,
        'village': s.village,
        'postal_code': s.postalCode,
        'bank_code': s.bankCode,
        'bank_name': s.bankName,
        'bank_account': s.bankAccount,
        'bank_account_name': s.bankAccountName,
        'bank_inquiry_trxid': s.bankInquiryTrxId,
      });

  Map<String, dynamic> toJson() => _json;

  /// [DateTime] → `DD-MM-YYYY`.
  static String? _formatDob(DateTime? d) => d == null
      ? null
      : '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';
}

/// Isi `response` dari `POST KycEndpoints.submit`.
///
/// ```json
/// { "submission_id": "KYC-20261201-000123", "status": "VERIFIED", "message": "..." }
/// ```
class KycSubmitModel {
  final String submissionId;
  final String status;
  final String? message;

  const KycSubmitModel({required this.submissionId, required this.status, this.message});

  factory KycSubmitModel.fromJson(Map<String, dynamic> json) => KycSubmitModel(
        submissionId: json['submission_id'] as String? ?? '',
        status: json['status'] as String? ?? '',
        message: json['message'] as String?,
      );

  Map<String, dynamic> toJson() => {'submission_id': submissionId, 'status': status, 'message': message};

  KycSubmissionResult toEntity() =>
      KycSubmissionResult(submissionId: submissionId, status: status, message: message);
}
