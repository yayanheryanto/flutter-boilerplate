import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/errors/app_failure.dart';
import 'package:emas/features/auction/domain/usecases/verify_npl_usecase.dart';

part 'npl_verify_state.dart';

/// Dialog NPL: verifikasi nomor ke server sebelum masuk live auction.
@injectable
class NplVerifyCubit extends Cubit<NplVerifyState> {
  final VerifyNplUseCase _verify;
  final GetVerifiedNplUseCase _getVerified;

  NplVerifyCubit(this._verify, this._getVerified) : super(const NplVerifyState());

  /// NPL yang sudah terverifikasi untuk lelang ini (isi otomatis dialog).
  String? lastVerified(String auctionId) => _getVerified(auctionId);

  Future<void> submit({required String auctionId, required String nplNumber}) async {
    emit(const NplVerifyState(status: NplVerifyStatus.loading));
    final result = await _verify((auctionId: auctionId, nplNumber: nplNumber));
    if (isClosed) return;
    emit(result.fold(
      (failure) => NplVerifyState(
        status: NplVerifyStatus.failure,
        // Pesan per field (`errors.npl_number`) bila ada, selain itu pesan umum.
        errorMessage: failure is ValidationFailure
            ? (failure.errors?['npl_number']?.firstOrNull ?? failure.message)
            : failure.message,
      ),
      (_) => const NplVerifyState(status: NplVerifyStatus.success),
    ));
  }

  /// User mengubah input → hapus pesan error lama.
  void clearError() {
    if (state.status == NplVerifyStatus.failure) emit(const NplVerifyState());
  }
}
