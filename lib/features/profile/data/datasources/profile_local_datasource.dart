import 'dart:convert';

import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/constants/constants.dart';
import 'package:emas/core/errors/app_exception.dart';
import 'package:emas/features/profile/data/models/profile_model.dart';

/// Cache hasil `GET /profile` terakhir — dipakai dashboard untuk menampilkan
/// status verifikasi seketika (dan saat offline) sebelum respons server datang.
abstract class ProfileLocalDataSource {
  Future<void> save(ProfileModel model);

  /// Profil tersimpan; `null` bila belum ada.
  Future<ProfileModel?> get();
}

@LazySingleton(as: ProfileLocalDataSource)
class HiveProfileLocalDataSource implements ProfileLocalDataSource {
  static const String _key = 'profile';

  Box<dynamic> get _box => Hive.box(Constants.cacheBox);

  @override
  Future<void> save(ProfileModel model) async {
    try {
      await _box.put(_key, jsonEncode(model.toJson()));
    } catch (e) {
      throw CacheException(message: 'Failed to save profile: $e');
    }
  }

  @override
  Future<ProfileModel?> get() async {
    try {
      final raw = _box.get(_key) as String?;
      if (raw == null) return null;
      return ProfileModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      throw CacheException(message: 'Failed to read profile: $e');
    }
  }
}
