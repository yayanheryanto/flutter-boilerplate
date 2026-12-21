import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:emas/core/utils/date_converter.dart';
import 'package:emas/features/auth/domain/entities/auth_entity.dart';

part 'auth_model.freezed.dart';
part 'auth_model.g.dart';

// `abstract` wajib sejak freezed 3.
@freezed
abstract class AuthModel with _$AuthModel {
  const factory AuthModel({
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(defaultValue: '') required String email,
    @JsonKey(name: 'display_name') String? displayName,
    @JsonKey(name: 'photo_url') String? photoUrl,
    @JsonKey(name: 'access_token') required String accessToken,
    @JsonKey(name: 'refresh_token') String? refreshToken,
    @JsonKey(name: 'token_expiry', fromJson: _parseExpiry) DateTime? tokenExpiry,
  }) = _AuthModel;

  factory AuthModel.fromJson(Map<String, dynamic> json) =>
      _$AuthModelFromJson(json);
}

/// `token_expiry` backend tanpa offset = UTC.
DateTime? _parseExpiry(String? value) => DateConverter.parseServer(value);

extension AuthModelMapper on AuthModel {
  AuthEntity toEntity() {
    return AuthEntity(
      userId: userId,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      accessToken: accessToken,
      refreshToken: refreshToken,
      tokenExpiry: tokenExpiry,
    );
  }
}

extension AuthEntityMapper on AuthEntity {
  AuthModel toModel() {
    return AuthModel(
      userId: userId,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      accessToken: accessToken,
      refreshToken: refreshToken,
      tokenExpiry: tokenExpiry,
    );
  }
}
