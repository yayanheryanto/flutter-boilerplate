import 'package:emas/features/npl/domain/entities/npl_product.dart';

/// `response` dari `GET /npl/products/{product_id}`:
/// ```json
/// {
///   "product_id": "MM4",
///   "price": 5000000,
///   "max_quantity": 10,
///   "branches": [
///     { "code": "JKS", "name": "Jakarta Selatan",
///       "schedules": [ { "schedule_id": "SCH-JKS-MM4-1", "start_at": "2026-12-15T10:00:00+07:00" } ] }
///   ]
/// }
/// ```
class NplProductModel {
  final Map<String, dynamic> json;

  const NplProductModel(this.json);

  factory NplProductModel.fromJson(Map<String, dynamic> json) => NplProductModel(json);

  NplProduct toEntity() => NplProduct(
        productId: json['product_id']?.toString() ?? '',
        price: (json['price'] as num?)?.toInt() ?? 0,
        maxQuantity: (json['max_quantity'] as num?)?.toInt() ?? 10,
        branches: [
          for (final b in (json['branches'] as List<dynamic>?) ?? const [])
            if (b is Map)
              NplBranch(
                code: b['code']?.toString() ?? '',
                name: b['name']?.toString() ?? '',
                schedules: [
                  for (final s in (b['schedules'] as List<dynamic>?) ?? const [])
                    if (s is Map && DateTime.tryParse(s['start_at']?.toString() ?? '') != null)
                      NplSchedule(
                        id: s['schedule_id']?.toString() ?? '',
                        startAt: DateTime.parse(s['start_at'].toString()).toLocal(),
                      ),
                ],
              ),
        ],
      );
}
