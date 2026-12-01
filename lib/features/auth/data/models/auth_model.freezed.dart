// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuthModel {

@JsonKey(name: 'user_id') String get userId; String get email;@JsonKey(name: 'display_name') String? get displayName;@JsonKey(name: 'photo_url') String? get photoUrl;@JsonKey(name: 'access_token') String get accessToken;@JsonKey(name: 'refresh_token') String? get refreshToken;@JsonKey(name: 'token_expiry') DateTime? get tokenExpiry;/// `false` = belum verifikasi akun (KYC) → dashboard menampilkan kartu
/// "Verifikasi Akun Sekarang!".
@JsonKey(name: 'is_account_verified') bool get isAccountVerified;
/// Create a copy of AuthModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthModelCopyWith<AuthModel> get copyWith => _$AuthModelCopyWithImpl<AuthModel>(this as AuthModel, _$identity);

  /// Serializes this AuthModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AuthModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthModel&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.accessToken, _this.accessToken) || other.accessToken == _this.accessToken)&&(identical(other.refreshToken, _this.refreshToken) || other.refreshToken == _this.refreshToken)&&(identical(other.tokenExpiry, _this.tokenExpiry) || other.tokenExpiry == _this.tokenExpiry)&&(identical(other.isAccountVerified, _this.isAccountVerified) || other.isAccountVerified == _this.isAccountVerified));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuthModel;
  return Object.hash(runtimeType,_this.userId,_this.email,_this.displayName,_this.photoUrl,_this.accessToken,_this.refreshToken,_this.tokenExpiry,_this.isAccountVerified);
}

@override
String toString() {
  final _this = this as AuthModel;
  return 'AuthModel(userId: ${_this.userId}, email: ${_this.email}, displayName: ${_this.displayName}, photoUrl: ${_this.photoUrl}, accessToken: ${_this.accessToken}, refreshToken: ${_this.refreshToken}, tokenExpiry: ${_this.tokenExpiry}, isAccountVerified: ${_this.isAccountVerified})';
}


}

/// @nodoc
abstract mixin class $AuthModelCopyWith<$Res>  {
  factory $AuthModelCopyWith(AuthModel value, $Res Function(AuthModel) _then) = _$AuthModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'user_id') String userId, String email,@JsonKey(name: 'display_name') String? displayName,@JsonKey(name: 'photo_url') String? photoUrl,@JsonKey(name: 'access_token') String accessToken,@JsonKey(name: 'refresh_token') String? refreshToken,@JsonKey(name: 'token_expiry') DateTime? tokenExpiry,@JsonKey(name: 'is_account_verified') bool isAccountVerified
});




}
/// @nodoc
class _$AuthModelCopyWithImpl<$Res>
    implements $AuthModelCopyWith<$Res> {
  _$AuthModelCopyWithImpl(this._self, this._then);

  final AuthModel _self;
  final $Res Function(AuthModel) _then;

/// Create a copy of AuthModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? email = null,Object? displayName = freezed,Object? photoUrl = freezed,Object? accessToken = null,Object? refreshToken = freezed,Object? tokenExpiry = freezed,Object? isAccountVerified = null,}) {
  return _then(AuthModel(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,refreshToken: freezed == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String?,tokenExpiry: freezed == tokenExpiry ? _self.tokenExpiry : tokenExpiry // ignore: cast_nullable_to_non_nullable
as DateTime?,isAccountVerified: null == isAccountVerified ? _self.isAccountVerified : isAccountVerified // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AuthModel].
extension AuthModelPatterns on AuthModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthModel value)  $default,){
final _that = this;
switch (_that) {
case _AuthModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthModel value)?  $default,){
final _that = this;
switch (_that) {
case _AuthModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId,  String email, @JsonKey(name: 'display_name')  String? displayName, @JsonKey(name: 'photo_url')  String? photoUrl, @JsonKey(name: 'access_token')  String accessToken, @JsonKey(name: 'refresh_token')  String? refreshToken, @JsonKey(name: 'token_expiry')  DateTime? tokenExpiry, @JsonKey(name: 'is_account_verified')  bool isAccountVerified)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthModel() when $default != null:
return $default(_that.userId,_that.email,_that.displayName,_that.photoUrl,_that.accessToken,_that.refreshToken,_that.tokenExpiry,_that.isAccountVerified);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId,  String email, @JsonKey(name: 'display_name')  String? displayName, @JsonKey(name: 'photo_url')  String? photoUrl, @JsonKey(name: 'access_token')  String accessToken, @JsonKey(name: 'refresh_token')  String? refreshToken, @JsonKey(name: 'token_expiry')  DateTime? tokenExpiry, @JsonKey(name: 'is_account_verified')  bool isAccountVerified)  $default,) {final _that = this;
switch (_that) {
case _AuthModel():
return $default(_that.userId,_that.email,_that.displayName,_that.photoUrl,_that.accessToken,_that.refreshToken,_that.tokenExpiry,_that.isAccountVerified);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'user_id')  String userId,  String email, @JsonKey(name: 'display_name')  String? displayName, @JsonKey(name: 'photo_url')  String? photoUrl, @JsonKey(name: 'access_token')  String accessToken, @JsonKey(name: 'refresh_token')  String? refreshToken, @JsonKey(name: 'token_expiry')  DateTime? tokenExpiry, @JsonKey(name: 'is_account_verified')  bool isAccountVerified)?  $default,) {final _that = this;
switch (_that) {
case _AuthModel() when $default != null:
return $default(_that.userId,_that.email,_that.displayName,_that.photoUrl,_that.accessToken,_that.refreshToken,_that.tokenExpiry,_that.isAccountVerified);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuthModel implements AuthModel {
  const _AuthModel({@JsonKey(name: 'user_id') required this.userId, required this.email, @JsonKey(name: 'display_name') this.displayName, @JsonKey(name: 'photo_url') this.photoUrl, @JsonKey(name: 'access_token') required this.accessToken, @JsonKey(name: 'refresh_token') this.refreshToken, @JsonKey(name: 'token_expiry') this.tokenExpiry, @JsonKey(name: 'is_account_verified') this.isAccountVerified = false});
  factory _AuthModel.fromJson(Map<String, dynamic> json) => _$AuthModelFromJson(json);

@override@JsonKey(name: 'user_id') final  String userId;
@override final  String email;
@override@JsonKey(name: 'display_name') final  String? displayName;
@override@JsonKey(name: 'photo_url') final  String? photoUrl;
@override@JsonKey(name: 'access_token') final  String accessToken;
@override@JsonKey(name: 'refresh_token') final  String? refreshToken;
@override@JsonKey(name: 'token_expiry') final  DateTime? tokenExpiry;
/// `false` = belum verifikasi akun (KYC) → dashboard menampilkan kartu
/// "Verifikasi Akun Sekarang!".
@override@JsonKey(name: 'is_account_verified') final  bool isAccountVerified;

/// Create a copy of AuthModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthModelCopyWith<_AuthModel> get copyWith => __$AuthModelCopyWithImpl<_AuthModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuthModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthModel&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.email, email) || other.email == email)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken)&&(identical(other.tokenExpiry, tokenExpiry) || other.tokenExpiry == tokenExpiry)&&(identical(other.isAccountVerified, isAccountVerified) || other.isAccountVerified == isAccountVerified));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,email,displayName,photoUrl,accessToken,refreshToken,tokenExpiry,isAccountVerified);
}

@override
String toString() {
    return 'AuthModel(userId: $userId, email: $email, displayName: $displayName, photoUrl: $photoUrl, accessToken: $accessToken, refreshToken: $refreshToken, tokenExpiry: $tokenExpiry, isAccountVerified: $isAccountVerified)';
}


}

/// @nodoc
abstract mixin class _$AuthModelCopyWith<$Res> implements $AuthModelCopyWith<$Res> {
  factory _$AuthModelCopyWith(_AuthModel value, $Res Function(_AuthModel) _then) = __$AuthModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'user_id') String userId, String email,@JsonKey(name: 'display_name') String? displayName,@JsonKey(name: 'photo_url') String? photoUrl,@JsonKey(name: 'access_token') String accessToken,@JsonKey(name: 'refresh_token') String? refreshToken,@JsonKey(name: 'token_expiry') DateTime? tokenExpiry,@JsonKey(name: 'is_account_verified') bool isAccountVerified
});




}
/// @nodoc
class __$AuthModelCopyWithImpl<$Res>
    implements _$AuthModelCopyWith<$Res> {
  __$AuthModelCopyWithImpl(this._self, this._then);

  final _AuthModel _self;
  final $Res Function(_AuthModel) _then;

/// Create a copy of AuthModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? email = null,Object? displayName = freezed,Object? photoUrl = freezed,Object? accessToken = null,Object? refreshToken = freezed,Object? tokenExpiry = freezed,Object? isAccountVerified = null,}) {
  return _then(_AuthModel(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,refreshToken: freezed == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String?,tokenExpiry: freezed == tokenExpiry ? _self.tokenExpiry : tokenExpiry // ignore: cast_nullable_to_non_nullable
as DateTime?,isAccountVerified: null == isAccountVerified ? _self.isAccountVerified : isAccountVerified // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
