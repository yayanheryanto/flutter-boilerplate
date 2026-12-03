import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:emas/features/profile/domain/entities/profile_settings.dart';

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

/// Mode ubah data dari halaman Pengaturan Profil.
///
/// Form KYC dibuka dengan `extra: UserProfile`: terisi data akun saat ini,
/// tanpa stepper, judul "Ubah …", tombol "Simpan". NIK & foto KTP terkunci.
abstract final class KycProfileEdit {
  /// Data profil bila halaman dibuka dalam mode ini.
  static UserProfile? of(GoRouterState state) {
    final extra = state.extra;
    return extra is UserProfile ? extra : null;
  }

  /// Pesan sementara sampai endpoint ubah data tersedia.
  static const String saveUnavailableMessage = 'Penyimpanan perubahan data belum tersedia.';
}
