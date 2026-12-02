import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/utils/cancel_signal.dart';
import 'package:emas/features/kyc/domain/entities/ktp_data.dart';
import 'package:emas/features/kyc/domain/kyc_error_codes.dart';
import 'package:emas/features/kyc/domain/usecases/scan_ktp_usecase.dart';

part 'ktp_ocr_state.dart';

/// OCR foto e-KTP di halaman Verifikasi KTP.
///
/// Form terkunci sampai [KtpOcrSuccess]; setelah itu NIK tetap terkunci
/// (dari OCR), field lain bisa diedit.
@injectable
class KtpOcrCubit extends Cubit<KtpOcrState> {
  final ScanKtpUseCase _scanKtp;

  KtpOcrCubit(this._scanKtp) : super(const KtpOcrInitial());

  /// Pembatal upload OCR yang sedang berjalan; dibatalkan saat cubit ditutup
  /// (user meninggalkan halaman) agar upload foto tidak terus berjalan.
  CancelSignal? _scanCancel;

  /// Pulihkan hasil OCR sebelumnya (mis. saat mengubah data dari halaman
  /// Review) tanpa memanggil OCR lagi.
  void restore(KtpData data, {required String imagePath}) {
    emit(KtpOcrSuccess(data, imagePath: imagePath));
  }

  Future<void> scan(String imagePath) async {
    if (state is KtpOcrScanning) return;
    final previous = state;
    emit(const KtpOcrScanning());

    final cancel = _scanCancel = CancelSignal();
    final result = await _scanKtp(imagePath, cancel: cancel);
    if (isClosed || cancel.isCancelled) return;

    result.fold(
      // Gagal → kembali ke kondisi sebelumnya (data OCR lama tetap dipakai
      // bila ada), plus pesan error untuk ditampilkan.
      (failure) => emit(
        KtpOcrFailure(KycErrorCodes.messageOf(failure.code, failure.message), previous: previous),
      ),
      (data) => emit(KtpOcrSuccess(data, imagePath: imagePath)),
    );
  }

  @override
  Future<void> close() {
    _scanCancel?.cancel();
    return super.close();
  }
}
