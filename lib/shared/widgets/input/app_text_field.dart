import 'package:emas/shared/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Gaya bersama [AppTextField] & [AppPasswordField] (Figma: komponen `form`).
///
/// Label 12 SemiBold abu, jarak 4 ke field; isi 14 Medium; latar sama dengan
/// halaman; border 1px `#D4D4D4`, radius 8; error = border merah + teks merah
/// 14 Medium di bawah field, rata kiri dengan tepi field (tanpa indentasi).
abstract final class AppFieldStyle {
  /// Latar field nonaktif / terkunci (mis. NIK hasil OCR) — dibedakan dari
  /// field aktif yang transparan (mengikuti latar halaman, Figma `#F8F9FB`).
  static const Color disabledFill = AppColors.neutral100;

  static const double radius = 8;
  static const double labelGap = 4;

  static const TextStyle text = TextStyle(
    color: AppColors.textDark,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle hint = TextStyle(
    color: AppColors.textHint,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle label = TextStyle(
    color: AppColors.textLabel,
    fontSize: 12,
    height: 18 / 12,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle error = TextStyle(
    color: AppColors.error500,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  /// Jarak isi field dari tepi kiri/kanan.
  static const double horizontalPadding = 16;

  static OutlineInputBorder _border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide(color: color, width: width),
      );

  static InputDecoration decoration({
    String? hint,
    String? helperText,
    bool enabled = true,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppFieldStyle.hint,
      errorStyle: error,
      errorMaxLines: 3,
      helperText: helperText,
      filled: true,
      fillColor: enabled ? Colors.transparent : disabledFill,
      isDense: true,
      // Teks error/helper Flutter mengikuti padding kiri contentPadding. Agar
      // error rata dengan tepi field (desain), padding kiri dibuat 0 dan jarak
      // isi field diganti spacer di prefixIcon.
      contentPadding: const EdgeInsets.fromLTRB(0, 15, horizontalPadding, 15),
      prefixIcon: prefixIcon ?? const SizedBox(width: horizontalPadding),
      prefixIconConstraints: prefixIcon == null
          ? const BoxConstraints(minWidth: horizontalPadding, maxWidth: horizontalPadding)
          : null,
      suffixIcon: suffixIcon,
      border: _border(AppColors.border),
      enabledBorder: _border(AppColors.border),
      disabledBorder: _border(AppColors.neutral200),
      focusedBorder: _border(AppColors.borderFocused, 1.5),
      errorBorder: _border(AppColors.error500),
      focusedErrorBorder: _border(AppColors.error500, 1.5),
    );
  }

  static Widget withLabel(String? text, Widget field) {
    if (text == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text, style: label),
        const SizedBox(height: labelGap),
        field,
      ],
    );
  }
}

class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;

  /// Error dari luar (mis. validasi server 422). Tampil bersama/menimpa
  /// hasil [validator].
  final String? errorText;
  final String? helperText;
  final IconData? prefixIcon;
  final Widget? suffix;
  final bool enabled;
  final bool readOnly;
  final int? maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final VoidCallback? onTap;
  final String? Function(String?)? validator;
  final FocusNode? focusNode;
  final bool autofocus;

  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.errorText,
    this.helperText,
    this.prefixIcon,
    this.suffix,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.validator,
    this.focusNode,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      controller: controller,
      enabled: enabled,
      readOnly: readOnly,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      onTap: onTap,
      validator: validator,
      // `decoration.errorText` ditimpa error validator oleh TextFormField,
      // jadi error dari luar dipasang lewat `forceErrorText` (Flutter 3.24+).
      forceErrorText: errorText,
      focusNode: focusNode,
      autofocus: autofocus,
      style: AppFieldStyle.text,
      decoration: AppFieldStyle.decoration(
        hint: hint,
        helperText: helperText,
        enabled: enabled,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, color: AppColors.textHint),
        suffixIcon: suffix,
      ),
    );

    return AppFieldStyle.withLabel(label, field);
  }
}

class AppPasswordField extends StatefulWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;

  /// Error dari luar (mis. validasi server 422).
  final String? errorText;
  final void Function(String)? onChanged;
  final String? Function(String?)? validator;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final Widget? prefixIcon;

  const AppPasswordField({
    super.key,
    this.controller,
    this.label = 'Password',
    this.hint = 'Enter password',
    this.errorText,
    this.onChanged,
    this.validator,
    this.focusNode,
    this.textInputAction,
    this.prefixIcon,
  });

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      controller: widget.controller,
      obscureText: _obscureText,
      focusNode: widget.focusNode,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      validator: widget.validator,
      forceErrorText: widget.errorText,
      style: AppFieldStyle.text,
      decoration: AppFieldStyle.decoration(
        hint: widget.hint,
        prefixIcon: widget.prefixIcon,
        suffixIcon: IconButton(
          // Figma: ikon mata terbuka saat password tersembunyi (tap = lihat).
          icon: Icon(
            _obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: AppColors.textDark,
          ),
          onPressed: () => setState(() => _obscureText = !_obscureText),
        ),
      ),
    );

    return AppFieldStyle.withLabel(widget.label, field);
  }
}

class AppSearchField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hint;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final VoidCallback? onClear;

  const AppSearchField({
    super.key,
    this.controller,
    this.hint = 'Search...',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: (controller?.text.isNotEmpty ?? false)
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  controller?.clear();
                  onClear?.call();
                },
              )
            : null,
      ),
    );
  }
}
