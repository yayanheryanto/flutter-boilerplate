import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

// ─── AppValidators ────────────────────────────────────────────────────────────

/// Composable validators for [TextFormField.validator].
///
/// ```dart
/// validator: AppValidators.compose([
///   AppValidators.required(),
///   AppValidators.email(),
/// ]),
/// ```
class AppValidators {
  AppValidators._();

  /// Composes multiple validators — runs in order, returns first error.
  static String? Function(String?) compose(List<String? Function(String?)> validators) {
    return (value) {
      for (final v in validators) {
        final error = v(value);
        if (error != null) return error;
      }
      return null;
    };
  }

  static String? Function(String?) required({
    String message = 'Kolom ini wajib diisi',
  }) {
    return (v) => (v == null || v.trim().isEmpty) ? message : null;
  }

  static String? Function(String?) email({
    String message = 'Masukkan alamat email yang valid',
  }) {
    return (v) {
      if (v == null || v.isEmpty) return null;
      final regex = RegExp(r'^[\w\.\-+]+@[\w\-]+\.[\w\-]{2,}$');
      return regex.hasMatch(v.trim()) ? null : message;
    };
  }

  static String? Function(String?) minLength(
    int min, {
    String? message,
  }) {
    return (v) {
      if (v == null || v.isEmpty) return null;
      return v.length < min ? (message ?? 'Minimal $min karakter') : null;
    };
  }

  static String? Function(String?) maxLength(
    int max, {
    String? message,
  }) {
    return (v) {
      if (v == null || v.isEmpty) return null;
      return v.length > max ? (message ?? 'Maksimal $max karakter') : null;
    };
  }

  static String? Function(String?) exactLength(
    int length, {
    String? message,
  }) {
    return (v) {
      if (v == null || v.isEmpty) return null;
      return v.length != length ? (message ?? 'Harus tepat $length karakter') : null;
    };
  }

  static String? Function(String?) numeric({
    String message = 'Hanya angka yang diperbolehkan',
  }) {
    return (v) {
      if (v == null || v.isEmpty) return null;
      return double.tryParse(v) == null ? message : null;
    };
  }

  static String? Function(String?) integer({
    String message = 'Masukkan bilangan bulat yang valid',
  }) {
    return (v) {
      if (v == null || v.isEmpty) return null;
      return int.tryParse(v) == null ? message : null;
    };
  }

  static String? Function(String?) phone({
    String message = 'Masukkan nomor telepon yang valid',
  }) {
    return (v) {
      if (v == null || v.isEmpty) return null;
      final digits = v.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
      return (digits.length >= 9 && digits.length <= 15 && RegExp(r'^\d+$').hasMatch(digits)) ? null : message;
    };
  }

  static String? Function(String?) url({
    String message = 'Masukkan URL yang valid',
  }) {
    return (v) {
      if (v == null || v.isEmpty) return null;
      final uri = Uri.tryParse(v);
      return (uri != null && uri.hasScheme && uri.host.isNotEmpty) ? null : message;
    };
  }

  /// Aturan password baru (register, reset, ubah password).
  static const String strongPasswordMessage =
      'Minimal 8 karakter terdiri dari huruf kecil dan besar, angka, serta karakter khusus';

  /// Minimal 8 karakter, huruf kecil, huruf besar, angka, dan karakter khusus
  /// (apa pun selain huruf/angka/spasi). Satu pesan lengkap untuk semua syarat.
  static bool isStrongPassword(String v) =>
      v.length >= 8 &&
      v.contains(RegExp(r'[a-z]')) &&
      v.contains(RegExp(r'[A-Z]')) &&
      v.contains(RegExp(r'\d')) &&
      v.contains(RegExp(r'[^A-Za-z0-9\s]'));

  static String? Function(String?) strongPassword({
    String message = strongPasswordMessage,
  }) {
    return (v) {
      if (v == null || v.isEmpty) return null;
      return isStrongPassword(v) ? null : message;
    };
  }

  static String? Function(String?) matchesOther(
    String? Function() getOtherValue, {
    String message = 'Nilai tidak cocok',
  }) {
    return (v) {
      if (v == null || v.isEmpty) return null;
      return v != getOtherValue() ? message : null;
    };
  }

  static String? Function(String?) range(
    num min,
    num max, {
    String? message,
  }) {
    return (v) {
      if (v == null || v.isEmpty) return null;
      final n = num.tryParse(v);
      if (n == null) return 'Masukkan angka yang valid';
      return (n < min || n > max) ? (message ?? 'Nilai harus antara $min dan $max') : null;
    };
  }

  static String? Function(String?) pattern(
    RegExp regex, {
    required String message,
  }) {
    return (v) {
      if (v == null || v.isEmpty) return null;
      return regex.hasMatch(v) ? null : message;
    };
  }

  static String? Function(String?) noSpecialChars({
    String message = 'Karakter khusus tidak diperbolehkan',
  }) {
    return (v) {
      if (v == null || v.isEmpty) return null;
      return RegExp(r'[^a-zA-Z0-9\s]').hasMatch(v) ? message : null;
    };
  }
}

// ─── AppInputFormatters ───────────────────────────────────────────────────────

/// Ready-to-use [TextInputFormatter] list builders.
///
/// ```dart
/// inputFormatters: AppInputFormatters.phone(),
/// ```
class AppInputFormatters {
  AppInputFormatters._();

  /// Allows only digits
  static List<TextInputFormatter> digitsOnly() => [
        FilteringTextInputFormatter.digitsOnly,
      ];

  /// Angka dengan pemisah ribuan titik: "125000000" → "125.000.000".
  /// Baca nilainya dengan [parseThousands].
  static List<TextInputFormatter> thousands() => [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(15),
        _ThousandsFormatter(),
      ];

  /// Nilai dari field [thousands] ("125.000.000" → 125000000); kosong → null.
  static int? parseThousands(String text) => int.tryParse(text.replaceAll(RegExp(r'\D'), ''));

  /// Allows digits and common phone chars: +, -, (, ), space
  static List<TextInputFormatter> phone() => [
        FilteringTextInputFormatter.allow(RegExp(r'[\d\+\-\(\)\s]')),
        LengthLimitingTextInputFormatter(16),
      ];

  /// Allows only letters (no digits, no specials)
  static List<TextInputFormatter> lettersOnly() => [
        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
      ];

  /// Auto-formats credit card number: "1234 5678 9012 3456"
  static List<TextInputFormatter> creditCard() => [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(16),
        _CreditCardFormatter(),
      ];

  /// Auto-formats expiry: "MM/YY"
  static List<TextInputFormatter> expiryDate() => [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
        _ExpiryDateFormatter(),
      ];

  /// Uppercase only
  static List<TextInputFormatter> uppercase() => [
        TextInputFormatter.withFunction(
          (oldValue, newValue) => newValue.copyWith(text: newValue.text.toUpperCase()),
        ),
      ];

  /// Decimal numbers (e.g. price)
  static List<TextInputFormatter> decimal({int decimalPlaces = 2}) => [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,' + decimalPlaces.toString() + r'}$')),
      ];

  /// Limits words count
  static List<TextInputFormatter> maxWords(int max) => [
        TextInputFormatter.withFunction((old, newVal) {
          final words = newVal.text.trim().split(RegExp(r'\s+'));
          if (words.length > max && newVal.text.endsWith(' ')) return old;
          return newVal;
        }),
      ];
}

class _ThousandsFormatter extends TextInputFormatter {
  static String format(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final text = format(digits);
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

class _CreditCardFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i != 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll('/', '');
    String formatted = digits;
    if (digits.length >= 2) {
      formatted = '${digits.substring(0, 2)}/${digits.substring(2)}';
    }
    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// ─── AppFormState ─────────────────────────────────────────────────────────────

/// Simple mixin to add standard form key + submit helpers to any StatefulWidget.
///
/// ```dart
/// class _MyFormState extends State<MyForm> with AppFormMixin {
///   void _submit() {
///     if (validateForm()) {
///       // proceed
///     }
///   }
/// }
/// ```
mixin AppFormMixin<T extends StatefulWidget> on State<T> {
  final formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  bool get isSubmitting => _isSubmitting;

  bool validateForm() => formKey.currentState?.validate() ?? false;

  void saveForm() => formKey.currentState?.save();

  void resetForm() => formKey.currentState?.reset();

  Future<void> submitForm(Future<void> Function() action) async {
    if (_isSubmitting) return;
    if (!validateForm()) return;

    setState(() => _isSubmitting = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
