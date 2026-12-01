import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/kyc/domain/entities/bank.dart';
import 'package:emas/features/kyc/domain/repositories/kyc_repository.dart';

/// Daftar bank untuk pilihan di halaman Informasi Data Bank.
@injectable
class GetBanksUseCase extends UseCase<List<Bank>, bool> {
  final KycRepository _repository;

  GetBanksUseCase(this._repository);

  /// [forceRefresh] `true` = abaikan cache (mis. tombol "Muat ulang").
  @override
  Future<Either<AppFailure, List<Bank>>> call(bool forceRefresh) =>
      _repository.getBanks(forceRefresh: forceRefresh);
}
