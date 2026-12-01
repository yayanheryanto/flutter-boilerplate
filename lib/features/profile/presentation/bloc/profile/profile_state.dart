part of 'profile_cubit.dart';

sealed class ProfileState {
  const ProfileState();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileLoaded extends ProfileState {
  final UserProfile profile;

  const ProfileLoaded(this.profile);
}

final class ProfileFailure extends ProfileState {
  final String message;

  const ProfileFailure(this.message);
}
