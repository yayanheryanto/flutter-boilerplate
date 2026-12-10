import 'package:equatable/equatable.dart';

/// Satu bagian panduan bayar yang bisa dibuka-tutup, mis. "ATM BCA".
///
/// Tiap langkah mendukung markup ringan:
/// - `**teks**` → tebal
/// - `[[teks]]` → tautan yang bisa ditekan
class PaymentInstruction extends Equatable {
  final String title;
  final List<String> steps;

  const PaymentInstruction({required this.title, required this.steps});

  @override
  List<Object?> get props => [title, steps];
}
