part of 'bank_list_cubit.dart';

sealed class BankListState extends Equatable {
  const BankListState();

  /// Daftar bank yang sudah dimuat; kosong bila belum / gagal.
  List<Bank> get banks => const [];

  @override
  List<Object?> get props => [];
}

final class BankListLoading extends BankListState {
  const BankListLoading();
}

final class BankListLoaded extends BankListState {
  @override
  final List<Bank> banks;

  const BankListLoaded(this.banks);

  @override
  List<Object?> get props => [banks];
}

final class BankListFailure extends BankListState {
  final String message;

  const BankListFailure(this.message);

  @override
  List<Object?> get props => [message];
}
