import 'package:emas/features/npl/domain/entities/npl_cart_item.dart';
import 'package:emas/features/npl/domain/entities/npl_order.dart';

/// Keranjang & hasil pesanan NPL ⇄ map JSON untuk `extra` GoRouter
/// (GoRouter meng-encode `extra`, jadi objek harus bisa jadi JSON).
abstract final class NplExtra {
  static const String cartType = 'NplCart';
  static const String orderType = 'NplOrder';

  static Map<String, dynamic> encodeCart(List<NplCartItem> items) => {
        '__type': cartType,
        'items': [
          for (final i in items)
            {
              'product_id': i.productId,
              'product_name': i.productName,
              'branch_code': i.branchCode,
              'branch_name': i.branchName,
              'schedule_id': i.scheduleId,
              'schedule_start_at': i.scheduleStartAt.toIso8601String(),
              'price': i.price,
              'quantity': i.quantity,
            },
        ],
      };

  static List<NplCartItem> decodeCart(Map<String, dynamic> m) => [
        for (final e in (m['items'] as List? ?? const []))
          if (e is Map)
            NplCartItem(
              productId: e['product_id'] as String? ?? '',
              productName: e['product_name'] as String? ?? '',
              branchCode: e['branch_code'] as String? ?? '',
              branchName: e['branch_name'] as String? ?? '',
              scheduleId: e['schedule_id'] as String? ?? '',
              scheduleStartAt: DateTime.tryParse(e['schedule_start_at'] as String? ?? '') ?? DateTime.now(),
              price: (e['price'] as num?)?.toInt() ?? 0,
              quantity: (e['quantity'] as num?)?.toInt() ?? 0,
            ),
      ];

  static Map<String, dynamic> encodeOrder(NplOrder o) => {
        '__type': orderType,
        'order_id': o.orderId,
        'status': o.status,
        'total_amount': o.totalAmount,
        'payment_method_name': o.paymentMethodName,
        'paid_at': o.paidAt?.toIso8601String(),
        'npls': [
          for (final n in o.npls)
            {
              'npl_number': n.nplNumber,
              'product_id': n.productId,
              'branch_name': n.branchName,
              'schedule_start_at': n.scheduleStartAt.toIso8601String(),
            },
        ],
      };

  static NplOrder decodeOrder(Map<String, dynamic> m) => NplOrder(
        orderId: m['order_id'] as String? ?? '',
        status: m['status'] as String? ?? '',
        totalAmount: (m['total_amount'] as num?)?.toInt() ?? 0,
        paymentMethodName: m['payment_method_name'] as String? ?? '',
        paidAt: DateTime.tryParse(m['paid_at'] as String? ?? ''),
        npls: [
          for (final e in (m['npls'] as List? ?? const []))
            if (e is Map)
              PurchasedNpl(
                nplNumber: e['npl_number'] as String? ?? '',
                productId: e['product_id'] as String? ?? '',
                branchName: e['branch_name'] as String? ?? '',
                scheduleStartAt: DateTime.tryParse(e['schedule_start_at'] as String? ?? '') ?? DateTime.now(),
              ),
        ],
      );
}
