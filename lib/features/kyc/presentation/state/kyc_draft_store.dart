import 'package:injectable/injectable.dart';

import 'package:emas/features/kyc/domain/entities/ktp_data.dart';

/// Data sementara selama alur verifikasi akun, dibagi antar halaman KYC.
///
/// - Halaman Verifikasi KTP menyimpan hasil OCR ke [ktp].
/// - Halaman Informasi Alamat memakai [ktp] untuk mengisi alamat otomatis.
///
/// Disimpan di memori saja (hilang saat aplikasi ditutup).
@lazySingleton
class KycDraftStore {
  KtpData? ktp;

  void clear() => ktp = null;
}
