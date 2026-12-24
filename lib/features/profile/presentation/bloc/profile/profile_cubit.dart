import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/profile/domain/entities/profile_settings.dart';
import 'package:emas/features/profile/domain/usecases/get_profile_settings_usecase.dart';

part 'profile_state.dart';

/// Data halaman Pengaturan Profil.
@injectable
class ProfileCubit extends Cubit<ProfileState> {
  final GetProfileSettingsUseCase _getProfile;

  ProfileCubit(this._getProfile) : super(const ProfileLoading());

  /// Pull-to-refresh saat data sudah tampil tidak kembali ke skeleton.
  Future<void> load() async {
    if (state is! ProfileLoaded) emit(const ProfileLoading());
    final result = await _getProfile();
    if (isClosed) return;
    result.fold(
      (failure) => emit(ProfileFailure(failure.message)),
      (profile) => emit(ProfileLoaded(profile)),
    );
  }
}
