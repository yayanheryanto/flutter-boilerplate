import 'package:emas/features/npl/domain/entities/npl_cart_item.dart';

/// Keranjang NPL ⇄ map JSON untuk `extra` GoRouter
/// (GoRouter meng-encode `extra`, jadi objek harus bisa jadi JSON).
abstract final class NplExtra {
  static const String cartType = 'NplCart';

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
}
