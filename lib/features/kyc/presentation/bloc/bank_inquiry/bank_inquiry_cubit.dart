import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/kyc/domain/entities/bank_account_inquiry.dart';
import 'package:emas/features/kyc/domain/usecases/inquire_bank_account_usecase.dart';

part 'bank_inquiry_state.dart';

/// Cek rekening di halaman Informasi Data Bank.
@injectable
class BankInquiryCubit extends Cubit<BankInquiryState> {
  final InquireBankAccountUseCase _inquire;

  BankInquiryCubit(this._inquire) : super(const BankInquiryIdle());

  Future<void> check({
    required String nik,
    required String bankCode,
    required String bankAccount,
  }) async {
    if (state is BankInquiryChecking) return;
    emit(const BankInquiryChecking());

    final result = await _inquire(
      InquireBankAccountParams(nik: nik, bankCode: bankCode, bankAccount: bankAccount),
    );
    if (isClosed) return;

    result.fold(
      (failure) => emit(BankInquiryFailure(failure.message)),
      (inquiry) => emit(BankInquirySuccess(inquiry)),
    );
  }
}
