import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/core/usecases/base_usecase.dart';
import 'package:emas/features/kyc/domain/entities/bank_account_inquiry.dart';
import 'package:emas/features/kyc/domain/repositories/kyc_repository.dart';

class InquireBankAccountParams extends Equatable {
  final String nik;
  final String bankCode;
  final String bankAccount;

  const InquireBankAccountParams({
    required this.nik,
    required this.bankCode,
    required this.bankAccount,
  });

  @override
  List<Object?> get props => [nik, bankCode, bankAccount];
}

/// Cek rekening bank untuk verifikasi akun.
@injectable
class InquireBankAccountUseCase extends UseCase<BankAccountInquiry, InquireBankAccountParams> {
  final KycRepository _repository;

  InquireBankAccountUseCase(this._repository);

  @override
  Future<Either<AppFailure, BankAccountInquiry>> call(InquireBankAccountParams params) {
    return _repository.inquireBankAccount(
      nik: params.nik,
      bankCode: params.bankCode,
      bankAccount: params.bankAccount.trim(),
    );
  }
}
