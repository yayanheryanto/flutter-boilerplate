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

  /// Nama berkode (`bank_code_name`), mis. "009 - BANK BNI". Dropdown memakai
  /// [name] saja; bank bernama sama ditampilkan sekali (lihat `BankListCubit`).
  final String label;

  /// `is_required_check_account_no`:
  /// - `true` → nama pemilik wajib dari "Cek Rekening" (field nama nonaktif);
  /// - `false` → tanpa cek rekening, nama pemilik diisi manual.
  final bool requiresAccountCheck;

  const Bank({required this.code, required this.name, required this.label, this.requiresAccountCheck = true});

  @override
  String toString() => label;

  @override
  List<Object?> get props => [code];
}
