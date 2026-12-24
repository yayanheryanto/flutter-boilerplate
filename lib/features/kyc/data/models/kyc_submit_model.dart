import 'package:emas/features/kyc/domain/entities/kyc_submission.dart';
import 'package:emas/features/kyc/domain/entities/ktp_data.dart';

/// Body `POST KycEndpoints.submit` (`/profile/verify-data`) — semua data
/// verifikasi akun.
///
/// `gender` L (laki-laki) / P (perempuan), `birth_date` YYYY-MM-DD,
/// `*_id` wilayah & `bank_id` dari daftar wilayah/bank.
///
/// Field kosong tidak dikirim. Saat ubah data dari Pengaturan Profil
/// (`KycSubmission.previous` terisi), hanya field yang berubah yang dikirim.
///
/// ```json
/// {
///   "nik": "0123456789876543",
///   "full_name": "Budi Santoso",
///   "gender": "L",
///   "birth_place": "Jakarta",
///   "birth_date": "1990-01-01",
///   "occupation": "Karyawan Swasta",
///   "citizenship": "WNI",
///   "ktp_image_base64": "iVBORw0KGgo...",
///   "full_address": "Jl. Contoh No. 1",
///   "rt": "001",
///   "rw": "002",
///   "province_id": "11111111-1111-4111-8111-111111111111",
///   "city_id": "22222222-2222-4222-8222-222222222222",
///   "district_id": "33333333-3333-4333-8333-333333333333",
///   "subdistrict_id": "44444444-4444-4444-8444-444444444444",
///   "bank_id": "55555555-5555-4555-8555-555555555555",
///   "bank_account_number": "1234567890",
///   "bank_account_holder_name": "Budi Santoso"
/// }
/// ```
class KycSubmitRequestModel {
  final Map<String, dynamic> _json;

  const KycSubmitRequestModel._(this._json);

  factory KycSubmitRequestModel.fromEntity(KycSubmission s, {required String? ktpImageBase64}) {
    final previous = s.previous;
    final saved = previous == null ? const <String, dynamic>{} : _fields(previous, null);
    return KycSubmitRequestModel._(
      _fields(s, ktpImageBase64)
        ..removeWhere((key, value) => value == null || value == '' || value == saved[key]),
    );
  }

  static Map<String, dynamic> _fields(KycSubmission s, String? ktpImageBase64) => {
        'nik': s.nik,
        'full_name': s.name,
        'gender': switch (s.gender) {
          KtpGender.male => 'L',
          KtpGender.female => 'P',
          null => null,
        },
        'birth_place': s.birthPlace,
        'birth_date': _formatDate(s.birthDate),
        'occupation': s.occupation,
        'citizenship': s.nationality,
        'ktp_image_base64': ktpImageBase64,
        'full_address': s.address,
        'rt': s.rt,
        'rw': s.rw,
        'province_id': s.provinceId,
        'city_id': s.cityId,
        'district_id': s.districtId,
        'subdistrict_id': s.villageId,
        'bank_id': s.bankId,
        'bank_account_number': s.bankAccount,
        'bank_account_holder_name': s.bankAccountName,
      };

  Map<String, dynamic> toJson() => _json;

  /// [DateTime] → `YYYY-MM-DD`.
  static String? _formatDate(DateTime? d) => d == null
      ? null
      : '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Isi `response` dari `POST KycEndpoints.submit` (`/profile/verify-data`).
///
/// ```json
/// { "submission_id": "KYC-20261201-000123", "status": "VERIFIED", "message": "..." }
/// ```
/// Semua field opsional: bentuk respons lain dari backend tetap dianggap
/// berhasil.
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
