import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/auth/domain/usecases/auth/get_cached_usecase.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';
import 'package:emas/features/profile/domain/usecases/get_profile_usecase.dart';

part 'dashboard_state.dart';

/// Tab aktif dashboard & status akun (verifikasi / dibekukan) dari
/// `GET /profile`.
@injectable
class DashboardCubit extends Cubit<DashboardState> {
  final GetCachedAuthUseCase _getCachedAuth;
  final GetCachedProfileUseCase _getCachedProfile;
  final GetProfileUseCase _getProfile;

  DashboardCubit(this._getCachedAuth, this._getCachedProfile, this._getProfile) : super(const DashboardState());

  void changeTab(int index) => emit(state.copyWith(navigationIndex: index));

  /// Status akun: tampilkan cache profil milik user ini seketika, lalu
  /// perbarui dari `GET /profile` (sumber kebenaran). Gagal → status terakhir
  /// dipertahankan.
  Future<void> loadAccountStatus() async {
    emit(state.copyWith(isAccountStatusLoading: true));

    if (state.kycStatus == null) {
      final userId = (await _getCachedAuth()).fold((_) => null, (auth) => auth?.userId);
      if (userId != null) {
        final cached = (await _getCachedProfile(userId)).fold((_) => null, (p) => p);
        if (cached != null && !isClosed) {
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
    if (isClosed) return;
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
