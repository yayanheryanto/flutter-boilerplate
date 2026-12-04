import 'package:emas/features/kyc/domain/entities/region.dart';

/// Item `response` endpoint wilayah (`/regions/*`).
///
/// ```json
/// { "id": "3171", "name": "KOTA JAKARTA SELATAN" }
/// { "id": "3171011001", "name": "KARET", "postal_code": "12920" }   // kelurahan
/// ```
class RegionModel {
  final String id;
  final String name;
  final String? postalCode;

  const RegionModel({required this.id, required this.name, this.postalCode});

  factory RegionModel.fromJson(Map<String, dynamic> json) => RegionModel(
        id: json['id']?.toString() ?? '',
        name: json['name'] as String? ?? '',
        postalCode: json['postal_code']?.toString(),
      );

  Region toEntity() {
    final postal = postalCode?.trim() ?? '';
    return Region(id: id.trim(), name: name.trim(), postalCode: postal.isEmpty ? null : postal);
  }
}
