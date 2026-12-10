import 'package:emas/features/npl/domain/entities/npl_product.dart';

/// Item `GET /npl/products`:
/// `{ "product_id": "MM4", "name": "Mobil", "price": 5000000, "max_quantity": 10 }`.
class NplProductModel {
  final Map<String, dynamic> json;

  const NplProductModel(this.json);

  factory NplProductModel.fromJson(Map<String, dynamic> json) => NplProductModel(json);

  NplProduct toEntity() => NplProduct(
        productId: json['product_id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        price: (json['price'] as num?)?.toInt() ?? 0,
        maxQuantity: (json['max_quantity'] as num?)?.toInt() ?? 10,
      );
}

/// `response` dari `GET /npl/products`: `{ "items": [...] }`.
class NplProductListModel {
  final List<NplProductModel> items;

  const NplProductListModel(this.items);

  factory NplProductListModel.fromJson(Map<String, dynamic> json) => NplProductListModel([
        for (final e in (json['items'] as List<dynamic>?) ?? const [])
          NplProductModel.fromJson(Map<String, dynamic>.from(e as Map)),
      ]);
}
