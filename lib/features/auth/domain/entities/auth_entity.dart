import 'package:equatable/equatable.dart';

class AuthEntity extends Equatable {
  final String userId;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String accessToken;
  final String? refreshToken;
  final DateTime? tokenExpiry;

  /// Sudah lolos verifikasi akun (KYC). `false` → tampilkan kartu verifikasi.
  final bool isAccountVerified;

  const AuthEntity({
    required this.userId,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.accessToken,
    this.refreshToken,
    this.tokenExpiry,
    this.isAccountVerified = false,
  });

  bool get isTokenExpired {
    if (tokenExpiry == null) return false;
    return DateTime.now().isAfter(tokenExpiry!);
  }

  @override
  List<Object?> get props => [
        userId,
        email,
        displayName,
        photoUrl,
        accessToken,
        refreshToken,
        tokenExpiry,
        isAccountVerified,
      ];
}
