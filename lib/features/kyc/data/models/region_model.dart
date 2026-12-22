import 'package:emas/features/kyc/domain/entities/region.dart';

/// Item `response` endpoint wilayah (`/regions/*`).
///
/// ```json
/// { "id": "3171", "name": "KOTA JAKARTA SELATAN" }
/// ```
class RegionModel {
  final String id;
  final String name;

  const RegionModel({required this.id, required this.name});

  factory RegionModel.fromJson(Map<String, dynamic> json) => RegionModel(
        id: json['id']?.toString() ?? '',
        name: json['name'] as String? ?? '',
      );

  Region toEntity() => Region(id: id.trim(), name: name.trim());
}
