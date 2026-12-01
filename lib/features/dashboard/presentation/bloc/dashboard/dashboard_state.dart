part of 'dashboard_bloc.dart';

class DashboardState extends Equatable {
  final int navigationIndex;
  final bool isRefreshing;

  /// `is_account_verified` dari sesi login. `null` = belum dibaca; kartu
  /// verifikasi hanya tampil bila `false`.
  final bool? isAccountVerified;

  const DashboardState({this.navigationIndex = 0, this.isRefreshing = false, this.isAccountVerified});

  bool get showVerificationBanner => isAccountVerified == false;

  DashboardState copyWith({int? navigationIndex, bool? isRefreshing, bool? isAccountVerified}) => DashboardState(
    navigationIndex: navigationIndex ?? this.navigationIndex,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    isAccountVerified: isAccountVerified ?? this.isAccountVerified,
  );

  @override
  List<Object?> get props => [navigationIndex, isRefreshing, isAccountVerified];
}
