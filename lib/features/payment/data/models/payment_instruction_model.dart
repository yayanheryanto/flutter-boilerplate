import 'package:emas/features/payment/domain/entities/payment_instruction.dart';

/// `response` dari `GET /payment-methods/{method_id}/instructions`:
/// `{ "items": [ { "title": "ATM BCA", "steps": ["…", "…"] } ] }`.
class PaymentInstructionListModel {
  final Map<String, dynamic> json;

  const PaymentInstructionListModel(this.json);

  factory PaymentInstructionListModel.fromJson(Map<String, dynamic> json) => PaymentInstructionListModel(json);

  List<PaymentInstruction> toEntities() => [
        for (final e in (json['items'] as List<dynamic>?) ?? const [])
          if (e is Map)
            PaymentInstruction(
              title: e['title']?.toString() ?? '',
              steps: [for (final s in (e['steps'] as List<dynamic>?) ?? const []) s.toString()],
            ),
      ];
}
