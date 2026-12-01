import 'package:equatable/equatable.dart';

/// Bank tujuan cek rekening, dari `GET KycEndpoints.banks`.
///
/// Sama bila [code] sama, agar bank tersimpan di draft tetap cocok dengan
/// item daftar yang baru dimuat.
class Bank extends Equatable {
  /// Kode bank 3 digit (`bank_code`).
  final String code;

  /// Nama bank saja (`bank_name_only`), mis. "BANK BNI".
  final String name;

  /// Teks untuk ditampilkan (`bank_code_name`), mis. "009 - BANK BNI". Dipakai
  /// di dropdown karena beberapa bank bernama sama (mis. BANK MEGA 014 & 426).
  final String label;

  const Bank({required this.code, required this.name, required this.label});

  @override
  String toString() => label;

  @override
  List<Object?> get props => [code];
}
