import 'package:emas/features/kyc/domain/entities/bank.dart';

/// Item `response` dari `GET KycEndpoints.banks`.
///
/// ```json
/// { "bank_code": "009", "bank_code_name": "009 - BANK BNI", "bank_name_only": "BANK BNI" }
/// ```
/// Nilai dari backend kadang berspasi di akhir; di-trim saat jadi entity.
class BankModel {
  final String bankCode;
  final String? bankCodeName;
  final String? bankNameOnly;

  const BankModel({required this.bankCode, this.bankCodeName, this.bankNameOnly});

  factory BankModel.fromJson(Map<String, dynamic> json) => BankModel(
        bankCode: json['bank_code'] as String? ?? '',
        bankCodeName: json['bank_code_name'] as String?,
        bankNameOnly: json['bank_name_only'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'bank_code': bankCode,
        'bank_code_name': bankCodeName,
        'bank_name_only': bankNameOnly,
      };

  Bank toEntity() {
    final code = bankCode.trim();
    final name = bankNameOnly?.trim() ?? '';
    final label = bankCodeName?.trim() ?? '';
    return Bank(
      code: code,
      name: name.isEmpty ? code : name,
      label: label.isNotEmpty ? label : '$code - $name',
    );
  }
}
