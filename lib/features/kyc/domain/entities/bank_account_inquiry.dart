import 'package:equatable/equatable.dart';

/// Hasil cek rekening (inquiry) yang berhasil (`rc == "00"`).
class BankAccountInquiry extends Equatable {
  /// Nama pemilik rekening (`customername`).
  final String accountHolder;

  /// ID transaksi inquiry (`trxid`), untuk dikirim saat submit verifikasi.
  final String transactionId;
  final String? transactionDate;
  final String? trackingRef;

  const BankAccountInquiry({
    required this.accountHolder,
    required this.transactionId,
    this.transactionDate,
    this.trackingRef,
  });

  @override
  List<Object?> get props => [accountHolder, transactionId, transactionDate, trackingRef];
}
