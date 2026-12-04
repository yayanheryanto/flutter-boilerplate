import 'package:equatable/equatable.dart';

/// Tingkat wilayah untuk alamat domisili.
enum RegionLevel { province, city, district, village }

/// Wilayah (provinsi / kota / kecamatan / kelurahan) dari endpoint wilayah.
///
/// Sama bila [id] sama, agar pilihan tersimpan di draft tetap cocok dengan
/// item daftar yang baru dimuat.
class Region extends Equatable {
  final String id;
  final String name;

  /// Kode pos; hanya ada di kelurahan (dipakai mengisi otomatis Kode Pos).
  final String? postalCode;

  const Region({required this.id, required this.name, this.postalCode});

  @override
  String toString() => name;

  @override
  List<Object?> get props => [id];
}
