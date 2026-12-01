import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/kyc/domain/entities/bank.dart';
import 'package:emas/features/kyc/domain/usecases/get_banks_usecase.dart';

part 'bank_list_state.dart';

/// Daftar bank untuk dropdown di halaman Informasi Data Bank.
@injectable
class BankListCubit extends Cubit<BankListState> {
  final GetBanksUseCase _getBanks;

  BankListCubit(this._getBanks) : super(const BankListLoading());

  Future<void> load({bool forceRefresh = false}) async {
    emit(const BankListLoading());
    final result = await _getBanks(forceRefresh);
    if (isClosed) return;
    result.fold(
      (failure) => emit(BankListFailure(failure.message)),
      (banks) => emit(BankListLoaded(banks)),
    );
  }
}
