import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Primary
  // Kuning brand (Figma: variable `color/yellow`, palet homepage).
  static const Color primary50 = Color(0xFFFFF3CE);
  static const Color primary100 = Color(0xFFFFEAAD);
  static const Color primary200 = Color(0xFFFFE084);
  static const Color primary300 = Color(0xFFFFD65A);
  static const Color primary400 = Color(0xFFFFCB31);
  static const Color primary500 = Color(0xFFFFC108);
  static const Color primary600 = Color(0xFFD5A107);
  static const Color primary700 = Color(0xFFAA8105);
  static const Color primary800 = Color(0xFF806104);
  static const Color primary900 = Color(0xFF554003);

  /// Teks/ikon di atas [primary500] (kontras; putih tidak terbaca di kuning).
  static const Color onPrimary = Color(0xFF262626);

  // Biru sekunder (Figma: judul halaman, panah back, link).
  static const Color secondary500 = Color(0xFF0077CC);

  // Neutral
  static const Color neutral50 = Color(0xFFF8FAFC);
  static const Color neutral100 = Color(0xFFF1F5F9);
  static const Color neutral200 = Color(0xFFE2E8F0);
  static const Color neutral300 = Color(0xFFCBD5E1);
  static const Color neutral400 = Color(0xFF94A3B8);
  static const Color neutral500 = Color(0xFF64748B);
  static const Color neutral600 = Color(0xFF475569);
  static const Color neutral700 = Color(0xFF334155);
  static const Color neutral800 = Color(0xFF1E293B);
  static const Color neutral900 = Color(0xFF0F172A);

  // Form / Text Colors
  static const Color textPrimary = Color(0xFF242424);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFF9E9E9E);
  static const Color textLabel = Color(0xFF737373);

  static const Color border = Color(0xFFD4D4D4);
  static const Color borderFocused = primary500;
  static const Color bgCard = Color(0xFFFFEBE0);

  static const Color inputBackground = Color(0xFFF8F9FB);

  /// Latar halaman (Figma `color/white`).
  static const Color background = Color(0xFFF8F9FB);

  /// Teks isi field & teks gelap (Figma `color/neutral-800`).
  static const Color textDark = Color(0xFF262626);

  // Success
  static const Color success50 = Color(0xFFF0FDF4);
  static const Color success500 = Color(0xFF22C55E);
  static const Color success600 = Color(0xFF16A34A);

  // Warning
  static const Color warning50 = Color(0xFFFFFBEB);
  static const Color warning500 = Color(0xFFF59E0B);
  static const Color warning600 = Color(0xFFD97706);

  // Error
  static const Color error50 = Color(0xFFFFF1F2);
  static const Color error500 = Color(0xFFE7000B);
  static const Color error600 = Color(0xFFDC2626);

  // Info
  static const Color info50 = Color(0xFFEFF6FF);
  static const Color info500 = Color(0xFF3B82F6);
  static const Color info600 = Color(0xFF2563EB);

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Colors.transparent;
  static const Color electricViolet = Color(0xff6f21ff);
  static const Color violet100 = Color(0xffd9b3ff);

  static const Color blue100 = Color(0xffb3d9ff);
  static const Color blue200 = Color(0xff21b1ff);
  static const Color turquoise400 = Color(0xff34cec3);

}
