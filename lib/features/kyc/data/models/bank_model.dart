import 'package:emas/features/kyc/domain/entities/bank.dart';

/// Item `response` dari `GET KycEndpoints.banks`.
///
/// ```json
/// { "id": "567", "bank_code": "567", "bank_name": "Allo Bank Indonesia" }
/// ```
class BankModel {
  final String id;
  final String bankCode;
  final String? bankName;

  const BankModel({required this.id, required this.bankCode, this.bankName});

  factory BankModel.fromJson(Map<String, dynamic> json) => BankModel(
        id: json['id']?.toString() ?? '',
        bankCode: json['bank_code']?.toString() ?? '',
        bankName: json['bank_name'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'bank_code': bankCode,
        'bank_name': bankName,
      };

  Bank toEntity() {
    final code = bankCode.trim();
    final name = bankName?.trim() ?? '';
    return Bank(id: id.trim(), code: code, name: name.isEmpty ? code : name);
  }
}
