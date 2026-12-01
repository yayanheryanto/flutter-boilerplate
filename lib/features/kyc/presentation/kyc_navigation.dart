import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Mode ubah data dari halaman Review Verifikasi.
///
/// Halaman form KYC dibuka dengan query `?edit=1`; tombol Lanjut lalu
/// menyimpan data dan kembali ke Review (bukan lanjut ke langkah berikutnya).
abstract final class KycEditMode {
  static const String _param = 'edit';

  /// Path [route] dalam mode ubah, mis. `/address-verification?edit=1`.
  static String path(String route) => '$route?$_param=1';

  static bool isActive(BuildContext context) =>
      GoRouterState.of(context).uri.queryParameters[_param] == '1';
}
