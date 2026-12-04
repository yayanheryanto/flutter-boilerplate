part of 'address_region_cubit.dart';

class AddressRegionState extends Equatable {
  final List<Region> provinces;
  final List<Region> cities;
  final List<Region> districts;
  final List<Region> villages;

  final Region? province;
  final Region? city;
  final Region? district;
  final Region? village;

  /// Tingkat yang sedang dimuat.
  final RegionLevel? loadingLevel;

  /// Tingkat yang gagal dimuat (tombol "Muat ulang").
  final RegionLevel? failedLevel;
  final String? failureMessage;

  const AddressRegionState({
    this.provinces = const [],
    this.cities = const [],
    this.districts = const [],
    this.villages = const [],
    this.province,
    this.city,
    this.district,
    this.village,
    this.loadingLevel,
    this.failedLevel,
    this.failureMessage,
  });

  /// Nilai `null` untuk field nullable dikirim lewat closure, mis.
  /// `city: () => null`.
  AddressRegionState _copy({
    List<Region>? provinces,
    List<Region>? cities,
    List<Region>? districts,
    List<Region>? villages,
    Region? Function()? province,
    Region? Function()? city,
    Region? Function()? district,
    Region? Function()? village,
    RegionLevel? Function()? loadingLevel,
    RegionLevel? Function()? failedLevel,
    String? Function()? failureMessage,
  }) =>
      AddressRegionState(
        provinces: provinces ?? this.provinces,
        cities: cities ?? this.cities,
        districts: districts ?? this.districts,
        villages: villages ?? this.villages,
        province: province != null ? province() : this.province,
        city: city != null ? city() : this.city,
        district: district != null ? district() : this.district,
        village: village != null ? village() : this.village,
        loadingLevel: loadingLevel != null ? loadingLevel() : this.loadingLevel,
        failedLevel: failedLevel != null ? failedLevel() : this.failedLevel,
        failureMessage: failureMessage != null ? failureMessage() : this.failureMessage,
      );

  @override
  List<Object?> get props => [
        provinces, cities, districts, villages,
        province, city, district, village,
        loadingLevel, failedLevel, failureMessage,
      ];
}
