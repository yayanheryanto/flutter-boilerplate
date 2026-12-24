import 'package:emas/features/kyc/domain/entities/region.dart';

/// Item `response` endpoint wilayah (`/profile/provinces`, `/cities`,
/// `/districts`, `/subdistricts`). Field lain tidak dipakai.
///
/// ```json
/// { "id": "3173", "megazip_code": "3173", "name": "Kota Administrasi Jakarta Barat", "province_id": "31" }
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
