import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/input/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// A labeled dropdown field using [DropdownMenu] (Flutter 3.3+).
///
/// Advantages over [DropdownButtonFormField]:
/// - Native `menuStyle` with full margin/padding/shape control
/// - Built-in search/filter support via [-enableSearch]
/// - Consistent Material 3 appearance
///
/// Generic over [T] — works with String, enums, or any value type.
///
/// ```dart
/// // Simple String list
/// AppDropdownField<String>(
///   label: 'Jenis Kelamin',
///   hint: 'Pilih jenis kelamin',
///   value: _jenisKelamin,
///   items: const ['Laki-laki', 'Perempuan'],
///   onChanged: (v) => setState(() => _jenisKelamin = v),
///   validator: (v) => v == null ? 'Wajib dipilih' : null,
/// )
///
/// // Custom display label + popup margin
/// AppDropdownField<MyEnum>(
///   label: 'Status',
///   hint: 'Pilih status',
///   value: _status,
///   items: MyEnum.values,
///   itemLabel: (e) => e.displayName,
///   onChanged: (v) => setState(() => _status = v),
///   menuMargin: EdgeInsets.symmetric(horizontal: 16),
/// )
/// ```
class AppDropdownField<T> extends StatefulWidget {
  final String label;
  final String hint;
  final T? value;
  final List<T> items;

  /// Optional: custom display string for each item.
  /// Defaults to [item.toString()].
  final String Function(T item)? itemLabel;

  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;
  final bool enabled;

  /// Margin around the popup menu.
  /// Defaults to [EdgeInsets.symmetric(vertical: 4)].
  final EdgeInsetsGeometry menuMargin;

  const AppDropdownField({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
    this.itemLabel,
    this.validator,
    this.enabled = true,
    this.menuMargin = const EdgeInsets.symmetric(vertical: 4),
  });

  @override
  State<AppDropdownField<T>> createState() => _AppDropdownFieldState<T>();
}

class _AppDropdownFieldState<T> extends State<AppDropdownField<T>> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.value != null) {
      _controller.text = _displayLabel(widget.value as T);
    }
  }

  @override
  void didUpdateWidget(AppDropdownField<T> old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value) {
      _controller.text =
      widget.value != null ? _displayLabel(widget.value as T) : '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _displayLabel(T item) =>
      widget.itemLabel != null ? widget.itemLabel!(item) : item.toString();

  InputDecorationTheme _decorationTheme({required bool hasError}) {
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppFieldStyle.radius),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecorationTheme(
      filled: true,
      fillColor: widget.enabled ? Colors.transparent : AppFieldStyle.disabledFill,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      hintStyle: AppFieldStyle.hint,
      border: border(AppColors.border),
      enabledBorder: border(hasError ? AppColors.error500 : AppColors.border),
      disabledBorder: border(AppColors.neutral200),
      focusedBorder: border(hasError ? AppColors.error500 : AppColors.borderFocused, 1.5),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return FormField<T>(
      initialValue: widget.value,
      validator: (_) => widget.validator?.call(widget.value),
      builder: (state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Label (sama dengan AppTextField) ─────────────────────────────
            Text(widget.label, style: AppFieldStyle.label),
            const SizedBox(height: AppFieldStyle.labelGap),

            // ── DropdownMenu ─────────────────────────────────────────────────
            DropdownMenu<T>(
              controller: _controller,
              enabled: widget.enabled,
              expandedInsets: EdgeInsets.zero, // fill parent width
              hintText: widget.hint,
              textStyle: AppFieldStyle.text,
              enableSearch: false,
              requestFocusOnTap: false,

              // Popup menu style — margin is fully controllable here
              menuStyle: MenuStyle(
                padding: WidgetStatePropertyAll(widget.menuMargin),
                backgroundColor: WidgetStatePropertyAll(scheme.surface),
                surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
                elevation: const WidgetStatePropertyAll(4),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    side: BorderSide(
                      color: scheme.outline.withValues(alpha: 0.2),
                    ),
                  ),
                ),
              ),

              // Match app input decoration theme
              // Gaya sama dengan AppTextField: aktif = transparan, nonaktif =
              // abu agar jelas bedanya.
              inputDecorationTheme: _decorationTheme(hasError: state.hasError),

              trailingIcon: const Icon(Icons.keyboard_arrow_down_rounded),
              selectedTrailingIcon:
              const Icon(Icons.keyboard_arrow_up_rounded),

              onSelected: (T? selected) {
                widget.onChanged(selected);
                state.didChange(selected);
              },

              dropdownMenuEntries: widget.items
                  .map(
                    (e) => DropdownMenuEntry<T>(
                  value: e,
                  label: _displayLabel(e),
                ),
              )
                  .toList(),
            ),

            // ── Error text ───────────────────────────────────────────────────
            if (state.hasError) ...[
              const SizedBox(height: AppFieldStyle.labelGap),
              Text(state.errorText!, style: AppFieldStyle.error),
            ],
          ],
        );
      },
    );
  }
}
