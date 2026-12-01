import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';
import 'package:emas/features/profile/domain/repositories/profile_repository.dart';

/// Profil untuk halaman Pengaturan Profil.
@injectable
class GetProfileUseCase extends UseCaseNoParams<UserProfile> {
  final ProfileRepository _repository;

  GetProfileUseCase(this._repository);

  @override
  Future<Either<AppFailure, UserProfile>> call() => _repository.getProfile();
}
