import 'package:equatable/equatable.dart';

/// Hasil verifikasi Nomor Peserta Lelang (NPL) untuk satu lelang.
class NplVerification extends Equatable {
  final String auctionId;
  final String nplNumber;

  /// Deposit NPL (Rupiah).
  final int deposit;

  const NplVerification({required this.auctionId, required this.nplNumber, required this.deposit});

  @override
  List<Object?> get props => [auctionId, nplNumber, deposit];
}
