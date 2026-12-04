import 'package:emas/features/kyc/domain/entities/bank.dart';

/// Item `response` dari `GET KycEndpoints.banks`.
///
/// ```json
/// { "bank_code": "009", "bank_name": "BANK BNI" }
/// ```
/// Nilai dari backend kadang berspasi di akhir; di-trim saat jadi entity.
class BankModel {
  final String bankCode;
  final String? bankName;

  const BankModel({required this.bankCode, this.bankName});

  factory BankModel.fromJson(Map<String, dynamic> json) => BankModel(
        bankCode: json['bank_code'] as String? ?? '',
        bankName: json['bank_name'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'bank_code': bankCode,
        'bank_name': bankName,
      };

  Bank toEntity() {
    final code = bankCode.trim();
    final name = bankName?.trim() ?? '';
    return Bank(code: code, name: name.isEmpty ? code : name);
  }
}
