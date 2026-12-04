part of 'dashboard_cubit.dart';

class DashboardState extends Equatable {
  final int navigationIndex;

  /// Status verifikasi akun dari `GET /profile` (atau cache profil terakhir).
  /// `null` = belum diketahui.
  final KycStatus? kycStatus;

  /// Status akun (aktif / dibekukan) dari `GET /profile`.
  final AccountStatus? accountStatus;

  /// Sedang memuat status dari server.
  final bool isAccountStatusLoading;

  const DashboardState({
    this.navigationIndex = 0,
    this.kycStatus,
    this.accountStatus,
    this.isAccountStatusLoading = false,
  });

  DashboardState copyWith({
    int? navigationIndex,
    KycStatus? kycStatus,
    AccountStatus? accountStatus,
    bool? isAccountStatusLoading,
  }) =>
      DashboardState(
        navigationIndex: navigationIndex ?? this.navigationIndex,
        kycStatus: kycStatus ?? this.kycStatus,
        accountStatus: accountStatus ?? this.accountStatus,
        isAccountStatusLoading: isAccountStatusLoading ?? this.isAccountStatusLoading,
      );

  @override
  List<Object?> get props => [navigationIndex, kycStatus, accountStatus, isAccountStatusLoading];
}
