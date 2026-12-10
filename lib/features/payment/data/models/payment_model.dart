import 'package:emas/features/payment/domain/entities/payment.dart';
import 'package:emas/features/payment/domain/entities/payment_instruction.dart';

/// `response` dari `GET /payments/{payment_id}`.
class PaymentModel {
  final Map<String, dynamic> json;

  const PaymentModel(this.json);

  factory PaymentModel.fromJson(Map<String, dynamic> json) => PaymentModel(json);

  Payment toEntity() {
    final method = json['payment_method'] is Map ? json['payment_method'] as Map : const <dynamic, dynamic>{};
    final reference = json['reference'] is Map ? json['reference'] as Map : const <dynamic, dynamic>{};
    return Payment(
      paymentId: json['payment_id']?.toString() ?? '',
      status: PaymentStatus.fromApi(json['status']?.toString()),
      methodId: method['id']?.toString() ?? '',
      methodName: method['name']?.toString() ?? '',
      bankName: json['bank_name']?.toString() ?? '',
      vaNumber: json['va_number']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      expiredAt: DateTime.tryParse(json['expired_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
      paidAt: DateTime.tryParse(json['paid_at']?.toString() ?? '')?.toLocal(),
      reference: PaymentReference(
        type: PaymentReferenceType.fromApi(reference['type']?.toString()),
        id: reference['id']?.toString() ?? '',
      ),
      instructions: [
        for (final e in (json['instructions'] as List<dynamic>?) ?? const [])
          if (e is Map)
            PaymentInstruction(
              title: e['title']?.toString() ?? '',
              steps: [for (final s in (e['steps'] as List<dynamic>?) ?? const []) s.toString()],
            ),
      ],
    );
  }
}
