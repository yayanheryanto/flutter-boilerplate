part of 'payment_guide_cubit.dart';

enum PaymentGuideStatus { loading, loaded, failure }

class PaymentGuideState extends Equatable {
  final PaymentGuideStatus status;
  final Payment? payment;
  final bool isChecking;
  final String? errorMessage;

  /// Pesan sekali tampil (toast) — [noticeId] naik tiap ada pesan baru.
  final String? noticeMessage;
  final int noticeId;

  const PaymentGuideState({
    this.status = PaymentGuideStatus.loading,
    this.payment,
    this.isChecking = false,
    this.errorMessage,
    this.noticeMessage,
    this.noticeId = 0,
  });

  PaymentGuideState copyWith({
    Payment? payment,
    bool? isChecking,
    String? noticeMessage,
    int? noticeId,
  }) =>
      PaymentGuideState(
        status: status,
        payment: payment ?? this.payment,
        isChecking: isChecking ?? this.isChecking,
        errorMessage: errorMessage,
        noticeMessage: noticeMessage ?? this.noticeMessage,
        noticeId: noticeId ?? this.noticeId,
      );

  @override
  List<Object?> get props => [status, payment, isChecking, errorMessage, noticeMessage, noticeId];
}
