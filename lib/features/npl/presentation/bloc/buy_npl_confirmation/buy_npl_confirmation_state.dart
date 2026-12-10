part of 'buy_npl_confirmation_cubit.dart';

enum MethodsStatus { loading, loaded, failure }

class BuyNplConfirmationState extends Equatable {
  final MethodsStatus methodsStatus;
  final List<PaymentMethod> methods;
  final PaymentMethod? selectedMethod;
  final bool agreeToTerms;
  final bool isPaying;

  /// Pesanan dibuat (`pending`) → ke halaman Cara Pembayaran.
  final NplOrder? order;

  /// Pesan gagal bayar (sekali tampil; [errorId] naik tiap gagal).
  final String? errorMessage;
  final int errorId;

  const BuyNplConfirmationState({
    this.methodsStatus = MethodsStatus.loading,
    this.methods = const [],
    this.selectedMethod,
    this.agreeToTerms = false,
    this.isPaying = false,
    this.order,
    this.errorMessage,
    this.errorId = 0,
  });

  bool get canPay => selectedMethod != null && agreeToTerms && !isPaying;

  BuyNplConfirmationState copyWith({
    MethodsStatus? methodsStatus,
    List<PaymentMethod>? methods,
    PaymentMethod? selectedMethod,
    bool? agreeToTerms,
    bool? isPaying,
    NplOrder? order,
    String? errorMessage,
    int? errorId,
  }) =>
      BuyNplConfirmationState(
        methodsStatus: methodsStatus ?? this.methodsStatus,
        methods: methods ?? this.methods,
        selectedMethod: selectedMethod ?? this.selectedMethod,
        agreeToTerms: agreeToTerms ?? this.agreeToTerms,
        isPaying: isPaying ?? this.isPaying,
        order: order ?? this.order,
        errorMessage: errorMessage ?? this.errorMessage,
        errorId: errorId ?? this.errorId,
      );

  @override
  List<Object?> get props =>
      [methodsStatus, methods, selectedMethod, agreeToTerms, isPaying, order, errorMessage, errorId];
}
