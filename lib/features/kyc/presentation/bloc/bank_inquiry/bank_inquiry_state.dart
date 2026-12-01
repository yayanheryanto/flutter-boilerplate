part of 'bank_inquiry_cubit.dart';

sealed class BankInquiryState extends Equatable {
  const BankInquiryState();

  @override
  List<Object?> get props => [];
}

final class BankInquiryIdle extends BankInquiryState {
  const BankInquiryIdle();
}

final class BankInquiryChecking extends BankInquiryState {
  const BankInquiryChecking();
}

final class BankInquirySuccess extends BankInquiryState {
  final BankAccountInquiry inquiry;

  const BankInquirySuccess(this.inquiry);

  @override
  List<Object?> get props => [inquiry];
}

final class BankInquiryFailure extends BankInquiryState {
  final String message;

  const BankInquiryFailure(this.message);

  @override
  List<Object?> get props => [message];
}
