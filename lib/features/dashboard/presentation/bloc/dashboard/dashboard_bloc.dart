import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/auth/domain/usecases/auth/get_cached_usecase.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';
import 'package:emas/features/profile/domain/usecases/get_profile_usecase.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

@injectable
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetCachedAuthUseCase _getCachedAuth;
  final GetCachedProfileUseCase _getCachedProfile;
  final GetProfileUseCase _getProfile;

  DashboardBloc(this._getCachedAuth, this._getCachedProfile, this._getProfile) : super(const DashboardState()) {
    on<DashboardTabChanged>((event, emit) => emit(state.copyWith(navigationIndex: event.index)));
    on<DashboardAccountStatusRequested>(_onAccountStatusRequested);
    on<DashboardRefreshRequested>((event, emit) async {
      add(const DashboardAccountStatusRequested());
      emit(state.copyWith(isRefreshing: true));
      await Future<void>.delayed(const Duration(milliseconds: 800));
      emit(state.copyWith(isRefreshing: false));
    });
  }

  /// Status verifikasi: tampilkan cache profil milik user ini seketika, lalu
  /// perbarui dari `GET /profile` (sumber kebenaran). Gagal → status terakhir
  /// dipertahankan.
  Future<void> _onAccountStatusRequested(DashboardAccountStatusRequested event, Emitter<DashboardState> emit) async {
    emit(state.copyWith(isAccountStatusLoading: true));

    if (state.kycStatus == null) {
      final userId = (await _getCachedAuth()).fold((_) => null, (auth) => auth?.userId);
      if (userId != null) {
        final cached = (await _getCachedProfile(userId)).fold((_) => null, (p) => p);
        if (cached != null) {
          emit(
            state.copyWith(
              kycStatus: cached.kycStatus,
              accountStatus: cached.accountStatus,
              kycRejectionReason: cached.kycRejectionReason,
            ),
          );
        }
      }
    }

    final result = await _getProfile();
    result.fold(
      (_) => emit(state.copyWith(isAccountStatusLoading: false)),
      (profile) => emit(
        state.copyWith(
          kycStatus: profile.kycStatus,
          accountStatus: profile.accountStatus,
          kycRejectionReason: profile.kycRejectionReason,
          isAccountStatusLoading: false,
        ),
      ),
    );
  }
}
