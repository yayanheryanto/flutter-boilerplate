import 'package:equatable/equatable.dart';

/// Pilihan bank, dari `GET KycEndpoints.banks`.
///
/// Sama bila [id] sama, agar bank tersimpan di draft tetap cocok dengan
/// item daftar yang baru dimuat.
class Bank extends Equatable {
  /// Dikirim sebagai `bank_id` saat submit verifikasi.
  final String id;

  /// Kode bank 3 digit (`bank_code`), untuk cek rekening.
  final String code;

  /// Nama bank (`bank_name`), mis. "BANK BNI". Ditampilkan di dropdown; bank
  /// bernama sama ditampilkan sekali (lihat `BankListCubit`).
  final String name;

  const Bank({required this.id, required this.code, required this.name});

  @override
  String toString() => name;

  @override
  List<Object?> get props => [id];
}
