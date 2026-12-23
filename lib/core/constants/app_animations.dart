/// Path animasi Lottie di `assets/animations/`.
///
/// Ditulis sebagai path biasa (bukan `Assets.…` dari flutter_gen) agar tetap
/// compile sebelum generator dijalankan ulang.
abstract final class AppAnimations {
  /// Centang hijau "berhasil" — "Success" oleh Darius Afchar (LottieFiles,
  /// Lottie Simple License).
  static const String success = 'assets/animations/success.json';

  /// Ilustrasi "akun terverifikasi" (Figma) yang dianimasikan: centang muncul
  /// berurutan, perisai pop, gembok bergoyang.
  static const String accountVerified = 'assets/animations/account_verified.json';

  /// Pekerja mengecat dinding di atas tangga — "Page en construction"
  /// (LottieFiles, diunggah user). Layer teks kosong & font Montserrat-nya
  /// dibuang, kanvas di-crop ke 400x350. Dipakai di halaman Fitur Belum
  /// Tersedia.
  static const String featureUnavailable =
      'assets/animations/feature_unavailable.json';

  /// Forklift mengangkat server berasap — "Server maintenance" (diunggah
  /// user), kanvas 2418x1600. Dipakai di halaman Server Sedang Dalam Perbaikan.
  static const String serverUnavailable =
      'assets/animations/server_unavailable.json';
}
