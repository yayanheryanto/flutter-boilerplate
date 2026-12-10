import 'package:emas/core/network/models/pagination_model.dart';
import 'package:emas/features/npl/domain/entities/npl_order.dart';
import 'package:emas/features/payment/domain/entities/payment_method.dart';

/// `response` dari `POST /npl/orders` & `GET /npl/orders/{order_id}`
/// (juga satu elemen `items` di `GET /npl/orders`).
class NplOrderModel {
  final Map<String, dynamic> json;

  const NplOrderModel(this.json);

  factory NplOrderModel.fromJson(Map<String, dynamic> json) => NplOrderModel(json);

  NplOrder toEntity() {
    final method = json['payment_method'] is Map ? json['payment_method'] as Map : const <dynamic, dynamic>{};
    return NplOrder(
      orderId: json['order_id']?.toString() ?? '',
      paymentId: json['payment_id']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      totalAmount: (json['total_amount'] as num?)?.toInt() ?? 0,
      paymentMethodName: method['name']?.toString() ?? '',
      expiredAt: _date(json['expired_at']),
      paidAt: _date(json['paid_at']),
      items: [
        for (final i in (json['items'] as List<dynamic>?) ?? const [])
          if (i is Map)
            NplOrderItem(
              productId: i['product_id']?.toString() ?? '',
              productName: i['product_name']?.toString() ?? '',
              branchName: i['branch_name']?.toString() ?? '',
              scheduleStartAt: _date(i['schedule_start_at']) ?? DateTime.now(),
              quantity: (i['quantity'] as num?)?.toInt() ?? 0,
              price: (i['price'] as num?)?.toInt() ?? 0,
            ),
      ],
      npls: [
        for (final n in (json['npls'] as List<dynamic>?) ?? const [])
          if (n is Map) purchasedNplFromJson(n),
      ],
    );
  }
}

PurchasedNpl purchasedNplFromJson(Map<dynamic, dynamic> n) => PurchasedNpl(
      nplNumber: n['npl_number']?.toString() ?? '',
      productId: n['product_id']?.toString() ?? '',
      productName: n['product_name']?.toString() ?? '',
      branchName: n['branch_name']?.toString() ?? '',
      scheduleStartAt: _date(n['schedule_start_at']) ?? DateTime.now(),
    );

DateTime? _date(Object? value) => DateTime.tryParse(value?.toString() ?? '')?.toLocal();

/// `response` dari `GET /npl/orders?status=&page=&per_page=`.
class NplOrderListModel {
  final Map<String, dynamic> json;

  const NplOrderListModel(this.json);

  factory NplOrderListModel.fromJson(Map<String, dynamic> json) => NplOrderListModel(json);

  NplPage<NplOrder> toEntity() {
    final items = [
      for (final e in (json['items'] as List<dynamic>?) ?? const [])
        if (e is Map) NplOrderModel(Map<String, dynamic>.from(e)).toEntity(),
    ];
    final pagination = PaginationModel.fromJson(json['pagination'], itemCount: items.length);
    return NplPage(items: items, page: pagination.page, hasMore: pagination.hasMore);
  }
}

/// `response` dari `GET /npls?status=&page=&per_page=`.
class PurchasedNplListModel {
  final Map<String, dynamic> json;

  const PurchasedNplListModel(this.json);

  factory PurchasedNplListModel.fromJson(Map<String, dynamic> json) => PurchasedNplListModel(json);

  NplPage<PurchasedNpl> toEntity() {
    final items = [
      for (final e in (json['items'] as List<dynamic>?) ?? const [])
        if (e is Map) purchasedNplFromJson(e),
    ];
    final pagination = PaginationModel.fromJson(json['pagination'], itemCount: items.length);
    return NplPage(items: items, page: pagination.page, hasMore: pagination.hasMore);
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
