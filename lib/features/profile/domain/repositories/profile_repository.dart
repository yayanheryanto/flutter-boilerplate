import 'package:fpdart/fpdart.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';

abstract class ProfileRepository {
  /// Profil user yang sedang login.
  Future<Either<AppFailure, UserProfile>> getProfile();
}
