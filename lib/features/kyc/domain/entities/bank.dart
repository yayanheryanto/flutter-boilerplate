import 'package:equatable/equatable.dart';

/// Bank tujuan cek rekening, dari `GET KycEndpoints.banks`.
///
/// Sama bila [code] sama, agar bank tersimpan di draft tetap cocok dengan
/// item daftar yang baru dimuat.
class Bank extends Equatable {
  /// Kode bank 3 digit (`bank_code`).
  final String code;

  /// Nama bank (`bank_name`), mis. "BANK BNI". Ditampilkan di dropdown; bank
  /// bernama sama ditampilkan sekali (lihat `BankListCubit`).
  final String name;

  const Bank({required this.code, required this.name});

  @override
  String toString() => name;

  @override
  List<Object?> get props => [code];
}
