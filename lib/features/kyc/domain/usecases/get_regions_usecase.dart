import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/kyc/domain/entities/region.dart';
import 'package:emas/features/kyc/domain/repositories/kyc_repository.dart';

/// Daftar wilayah satu tingkat untuk dropdown alamat domisili.
@injectable
class GetRegionsUseCase extends UseCase<List<Region>, RegionQuery> {
  final KycRepository _repository;

  GetRegionsUseCase(this._repository);

  @override
  Future<Either<AppFailure, List<Region>>> call(RegionQuery params) =>
      _repository.getRegions(params.level, parentId: params.parentId);
}

/// [parentId] = id wilayah induk; wajib kecuali [RegionLevel.province].
class RegionQuery extends Equatable {
  final RegionLevel level;
  final String? parentId;

  const RegionQuery(this.level, {this.parentId});

  @override
  List<Object?> get props => [level, parentId];
}
