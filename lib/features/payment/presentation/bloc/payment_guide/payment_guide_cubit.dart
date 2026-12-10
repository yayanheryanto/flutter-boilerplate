import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/payment/domain/entities/payment.dart';
import 'package:emas/features/payment/domain/usecases/get_payment_usecase.dart';

part 'payment_guide_state.dart';

/// Halaman Cara Pembayaran untuk satu tagihan: memuat VA & nominal, lalu
/// memantau status — otomatis tiap [pollInterval] selama `pending`, dan
/// manual lewat tombol "Cek Status Pembayaran".
@injectable
class PaymentGuideCubit extends Cubit<PaymentGuideState> {
  final GetPaymentUseCase _getPayment;
  final SimulatePaymentUseCase _simulatePaid;

  static const pollInterval = Duration(seconds: 5);

  Timer? _poll;
  String _paymentId = '';

  PaymentGuideCubit(this._getPayment, this._simulatePaid) : super(const PaymentGuideState());

  Future<void> load(String paymentId) async {
    _paymentId = paymentId;
    emit(const PaymentGuideState());
    final result = await _getPayment(paymentId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(PaymentGuideState(status: PaymentGuideStatus.failure, errorMessage: failure.message)),
      (payment) {
        emit(PaymentGuideState(status: PaymentGuideStatus.loaded, payment: payment));
        _schedulePoll();
      },
    );
  }

  /// Cek status. [manual] = ditekan pengguna (tampilkan loading & pesan bila belum dibayar).
  Future<void> checkStatus({bool manual = true}) async {
    if (state.payment == null || state.isChecking) return;
    if (manual) emit(state.copyWith(isChecking: true));
    final result = await _getPayment(_paymentId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(
        isChecking: false,
        noticeMessage: manual ? failure.message : null,
        noticeId: manual ? state.noticeId + 1 : null,
      )),
      (payment) {
        final stillPending = payment.status == PaymentStatus.pending;
        emit(state.copyWith(
          payment: payment,
          isChecking: false,
          noticeMessage: manual && stillPending ? 'Pembayaran belum diterima' : null,
          noticeId: manual && stillPending ? state.noticeId + 1 : null,
        ));
        _schedulePoll();
      },
    );
  }

  /// Sandbox: anggap nasabah sudah transfer, lalu status jadi `paid`.
  Future<void> simulatePaid() async {
    if (state.payment == null || state.isChecking) return;
    emit(state.copyWith(isChecking: true));
    final result = await _simulatePaid(_paymentId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(
        isChecking: false,
        noticeMessage: failure.message,
        noticeId: state.noticeId + 1,
      )),
      (payment) => emit(state.copyWith(payment: payment, isChecking: false)),
    );
  }

  void _schedulePoll() {
    _poll?.cancel();
    if (state.payment?.status != PaymentStatus.pending) return;
    _poll = Timer(pollInterval, () => unawaited(checkStatus(manual: false)));
  }

  @override
  Future<void> close() {
    _poll?.cancel();
    return super.close();
  }
}
