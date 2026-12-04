import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/kyc/domain/entities/region.dart';
import 'package:emas/features/kyc/domain/usecases/get_regions_usecase.dart';

part 'address_region_state.dart';

/// Pilihan wilayah bertingkat di halaman Informasi Alamat:
/// provinsi → kota → kecamatan → kelurahan. Memilih satu tingkat
/// mengosongkan tingkat di bawahnya lalu memuat daftar tingkat berikutnya.
@injectable
class AddressRegionCubit extends Cubit<AddressRegionState> {
  final GetRegionsUseCase _getRegions;

  AddressRegionCubit(this._getRegions) : super(const AddressRegionState());

  /// Muat provinsi, lalu (opsional) pulihkan pilihan tersimpan tingkat demi
  /// tingkat. Pilihan dicocokkan lewat id, atau nama (tanpa beda huruf besar/
  /// kecil) bila id tidak ada, mis. data alamat dari profil.
  Future<void> start({
    RegionPick? province,
    RegionPick? city,
    RegionPick? district,
    RegionPick? village,
  }) async {
    final provinces = await _load(RegionLevel.province);
    if (provinces == null) return;
    final p = _find(provinces, province);
    if (p == null) return;
    emit(state._copy(province: () => p));

    final cities = await _load(RegionLevel.city, parentId: p.id);
    final c = cities == null ? null : _find(cities, city);
    if (c == null) return;
    emit(state._copy(city: () => c));

    final districts = await _load(RegionLevel.district, parentId: c.id);
    final d = districts == null ? null : _find(districts, district);
    if (d == null) return;
    emit(state._copy(district: () => d));

    final villages = await _load(RegionLevel.village, parentId: d.id);
    final v = villages == null ? null : _find(villages, village);
    if (v != null) emit(state._copy(village: () => v));
  }

  Future<void> selectProvince(Region? region) async {
    if (region == state.province) return;
    emit(state._copy(
      province: () => region,
      city: () => null,
      district: () => null,
      village: () => null,
      cities: const [],
      districts: const [],
      villages: const [],
    ));
    if (region != null) await _load(RegionLevel.city, parentId: region.id);
  }

  Future<void> selectCity(Region? region) async {
    if (region == state.city) return;
    emit(state._copy(
      city: () => region,
      district: () => null,
      village: () => null,
      districts: const [],
      villages: const [],
    ));
    if (region != null) await _load(RegionLevel.district, parentId: region.id);
  }

  Future<void> selectDistrict(Region? region) async {
    if (region == state.district) return;
    emit(state._copy(district: () => region, village: () => null, villages: const []));
    if (region != null) await _load(RegionLevel.village, parentId: region.id);
  }

  void selectVillage(Region? region) => emit(state._copy(village: () => region));

  /// Muat ulang tingkat yang gagal dimuat.
  Future<void> retry() async {
    final level = state.failedLevel;
    if (level == null) return;
    final parentId = switch (level) {
      RegionLevel.province => null,
      RegionLevel.city => state.province?.id,
      RegionLevel.district => state.city?.id,
      RegionLevel.village => state.district?.id,
    };
    if (level != RegionLevel.province && parentId == null) return;
    await _load(level, parentId: parentId);
  }

  /// `null` bila gagal (state berisi pesan error).
  Future<List<Region>?> _load(RegionLevel level, {String? parentId}) async {
    emit(state._copy(loadingLevel: () => level, failedLevel: () => null, failureMessage: () => null));
    final result = await _getRegions(RegionQuery(level, parentId: parentId));
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(state._copy(
          loadingLevel: () => null,
          failedLevel: () => level,
          failureMessage: () => failure.message,
        ));
        return null;
      },
      (regions) {
        emit(state._copy(
          loadingLevel: () => null,
          provinces: level == RegionLevel.province ? regions : null,
          cities: level == RegionLevel.city ? regions : null,
          districts: level == RegionLevel.district ? regions : null,
          villages: level == RegionLevel.village ? regions : null,
        ));
        return regions;
      },
    );
  }

  static Region? _find(List<Region> regions, RegionPick? pick) {
    if (pick == null) return null;
    final id = pick.id?.trim() ?? '';
    final name = pick.name?.trim().toUpperCase() ?? '';
    for (final r in regions) {
      if (id.isNotEmpty ? r.id == id : r.name.toUpperCase() == name && name.isNotEmpty) return r;
    }
    return null;
  }
}

/// Pilihan wilayah tersimpan: id (draft) dan/atau nama (profil).
typedef RegionPick = ({String? id, String? name});
