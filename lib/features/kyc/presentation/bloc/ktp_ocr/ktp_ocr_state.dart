part of 'ktp_ocr_cubit.dart';

sealed class KtpOcrState extends Equatable {
  const KtpOcrState();

  /// Data OCR yang berlaku (juga saat gagal OCR ulang setelah sebelumnya
  /// berhasil).
  KtpOcrSuccess? get lastSuccess => switch (this) {
        final KtpOcrSuccess s => s,
        KtpOcrFailure(:final previous) => previous.lastSuccess,
        _ => null,
      };

  @override
  List<Object?> get props => [];
}

/// Belum ada foto: semua field selain foto dinonaktifkan.
final class KtpOcrInitial extends KtpOcrState {
  const KtpOcrInitial();
}

final class KtpOcrScanning extends KtpOcrState {
  const KtpOcrScanning();
}

final class KtpOcrSuccess extends KtpOcrState {
  final KtpData data;
  final String imagePath;

  const KtpOcrSuccess(this.data, {required this.imagePath});

  @override
  List<Object?> get props => [data, imagePath];
}

final class KtpOcrFailure extends KtpOcrState {
  final String message;
  final KtpOcrState previous;

  const KtpOcrFailure(this.message, {required this.previous});

  @override
  List<Object?> get props => [message, previous];
}
