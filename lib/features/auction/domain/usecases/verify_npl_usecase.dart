import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/auction/domain/entities/npl_verification.dart';
import 'package:emas/features/auction/domain/repositories/auction_repository.dart';

/// Verifikasi NPL sebelum masuk live auction; params = `(auctionId, nplNumber)`.
@injectable
class VerifyNplUseCase extends UseCase<NplVerification, ({String auctionId, String nplNumber})> {
  final AuctionRepository _repository;
  VerifyNplUseCase(this._repository);

  @override
  Future<Either<AppFailure, NplVerification>> call(({String auctionId, String nplNumber}) params) =>
      _repository.verifyNpl(auctionId: params.auctionId, nplNumber: params.nplNumber);
}

/// NPL terakhir yang lolos verifikasi untuk satu lelang (selama app
/// berjalan) — untuk mengisi otomatis dialog NPL.
@injectable
class GetVerifiedNplUseCase {
  final AuctionRepository _repository;
  GetVerifiedNplUseCase(this._repository);

  String? call(String auctionId) => _repository.verifiedNpl(auctionId);
}
