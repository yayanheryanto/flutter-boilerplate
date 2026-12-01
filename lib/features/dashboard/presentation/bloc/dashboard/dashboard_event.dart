part of 'dashboard_bloc.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();
  @override
  List<Object?> get props => [];
}

class DashboardTabChanged extends DashboardEvent {
  final int index;
  const DashboardTabChanged(this.index);
  @override
  List<Object?> get props => [index];
}

class DashboardRefreshRequested extends DashboardEvent {
  const DashboardRefreshRequested();
}

/// Baca status verifikasi akun dari sesi login (untuk kartu verifikasi).
class DashboardAccountStatusRequested extends DashboardEvent {
  const DashboardAccountStatusRequested();
}
