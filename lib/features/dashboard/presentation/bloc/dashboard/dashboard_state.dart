part of 'dashboard_bloc.dart';

class DashboardState extends Equatable {
  final int navigationIndex;
  final bool isRefreshing;

  /// Status verifikasi akun dari `GET /profile` (atau cache profil terakhir).
  /// `null` = belum diketahui.
  final KycStatus? kycStatus;

  /// Alasan penolakan bila [kycStatus] = rejected.
  final String? kycRejectionReason;

  /// Sedang memuat status dari server.
  final bool isAccountStatusLoading;

  const DashboardState({
    this.navigationIndex = 0,
    this.isRefreshing = false,
    this.kycStatus,
    this.kycRejectionReason,
    this.isAccountStatusLoading = false,
  });

  DashboardState copyWith({
    int? navigationIndex,
    bool? isRefreshing,
    KycStatus? kycStatus,
    String? kycRejectionReason,
    bool? isAccountStatusLoading,
  }) =>
      DashboardState(
        navigationIndex: navigationIndex ?? this.navigationIndex,
        isRefreshing: isRefreshing ?? this.isRefreshing,
        kycStatus: kycStatus ?? this.kycStatus,
        kycRejectionReason: kycStatus != null ? kycRejectionReason : this.kycRejectionReason,
        isAccountStatusLoading: isAccountStatusLoading ?? this.isAccountStatusLoading,
      );

  @override
  List<Object?> get props => [navigationIndex, isRefreshing, kycStatus, kycRejectionReason, isAccountStatusLoading];
}
