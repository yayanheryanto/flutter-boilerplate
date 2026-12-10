import 'package:emas/features/npl/domain/entities/npl_order.dart';
import 'package:emas/features/payment/domain/entities/payment_method.dart';

/// `response` dari `POST /npl/orders` & `GET /npl/orders/{order_id}`.
class NplOrderModel {
  final Map<String, dynamic> json;

  const NplOrderModel(this.json);

  factory NplOrderModel.fromJson(Map<String, dynamic> json) => NplOrderModel(json);

  NplOrder toEntity() {
    final method = json['payment_method'] is Map ? json['payment_method'] as Map : const {};
    return NplOrder(
      orderId: json['order_id']?.toString() ?? '',
      paymentId: json['payment_id']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      totalAmount: (json['total_amount'] as num?)?.toInt() ?? 0,
      paymentMethodName: method['name']?.toString() ?? '',
      paidAt: DateTime.tryParse(json['paid_at']?.toString() ?? '')?.toLocal(),
      npls: [
        for (final n in (json['npls'] as List<dynamic>?) ?? const [])
          if (n is Map)
            PurchasedNpl(
              nplNumber: n['npl_number']?.toString() ?? '',
              productId: n['product_id']?.toString() ?? '',
              branchName: n['branch_name']?.toString() ?? '',
              scheduleStartAt: DateTime.tryParse(n['schedule_start_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
            ),
      ],
    );
  }
}

/// `response` dari `GET /payment-methods`: `{ "items": [ { "id", "name", "logo_url" } ] }`.
/// `logo_url` kosong → logo lokal per `id`.
class PaymentMethodListModel {
  final List<Map<String, dynamic>> items;

  const PaymentMethodListModel(this.items);

  factory PaymentMethodListModel.fromJson(Map<String, dynamic> json) => PaymentMethodListModel([
        for (final e in (json['items'] as List<dynamic>?) ?? const [])
          if (e is Map) Map<String, dynamic>.from(e),
      ]);

  static const _localLogos = {
    'mega_va': 'assets/images/png/bank_mega.png',
    'bca_va': 'assets/images/png/bank_bca.png',
    'bri_va': 'assets/images/png/bank_bri.png',
    'mandiri_va': 'assets/images/png/bank_mandiri.png',
    'cimb_va': 'assets/images/png/bank_cimb.png',
    'dki_va': 'assets/images/png/bank_dki.png',
  };

  List<PaymentMethod> toEntities() => [
        for (final m in items)
          PaymentMethod(
            id: m['id']?.toString() ?? '',
            name: m['name']?.toString() ?? '',
            logoAsset: (m['logo_url']?.toString().isNotEmpty ?? false)
                ? m['logo_url'].toString()
                : _localLogos[m['id']] ?? '',
          ),
      ];
}
