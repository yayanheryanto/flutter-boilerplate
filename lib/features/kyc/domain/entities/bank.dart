import 'package:equatable/equatable.dart';

/// Bank tujuan cek rekening; [code] = kode bank 3 digit (`bank_code`).
class Bank extends Equatable {
  final String code;
  final String name;

  const Bank(this.code, this.name);

  // TODO(api): ganti dengan daftar bank dari backend bila tersedia.
  static const List<Bank> all = [
    Bank('014', 'BCA'),
    Bank('008', 'Bank Mandiri'),
    Bank('002', 'BRI'),
    Bank('009', 'BNI'),
    Bank('451', 'BSI'),
    Bank('022', 'CIMB Niaga'),
    Bank('013', 'Permata'),
    Bank('011', 'Danamon'),
    Bank('200', 'BTN'),
  ];

  static Bank? byCode(String? code) {
    for (final bank in all) {
      if (bank.code == code) return bank;
    }
    return null;
  }

  @override
  String toString() => name;

  @override
  List<Object?> get props => [code, name];
}
