import 'dart:io';

import 'package:flutter/services.dart';

import 'package:emas/core/utils/app_logger.dart';

/// Root CA tambahan yang dipercaya aplikasi, di luar bawaan sistem.
///
/// DigiCert TLS RSA4096 Root G5 belum ada di trust store perangkat lama
/// (mis. Android versi lama), sehingga koneksi HTTPS ke server yang
/// rantainya berujung di root ini gagal dengan `HandshakeException`.
abstract final class TrustedCertificates {
  static const List<String> assets = [
    'assets/certs/DigiCertTLSRSA4096RootG5.crt.pem',
  ];

  /// Pasang root CA tambahan untuk semua `HttpClient` `dart:io` di aplikasi:
  /// Dio (termasuk Dio refresh token), `cached_network_image`, dan
  /// `SvgPicture.network`. Panggil sekali di `main()` sebelum request pertama.
  ///
  /// Root bawaan sistem tetap dipercaya (`withTrustedRoots: true`), jadi ini
  /// menambah, bukan membatasi (bukan certificate pinning).
  static Future<void> install() async {
    final context = SecurityContext(withTrustedRoots: true);

    for (final asset in assets) {
      try {
        final data = await rootBundle.load(asset);
        context.setTrustedCertificatesBytes(data.buffer.asUint8List());
      } on TlsException catch (e) {
        // Sertifikat sudah ada di trust store sistem → aman diabaikan.
        AppLogger.w('Sertifikat $asset dilewati: ${e.message}', tag: 'TrustedCertificates');
      }
    }

    HttpOverrides.global = _TrustedCertificatesHttpOverrides(context);
  }
}

class _TrustedCertificatesHttpOverrides extends HttpOverrides {
  final SecurityContext _context;

  _TrustedCertificatesHttpOverrides(this._context);

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    // `context` dari pemanggil (bila ada) didahulukan.
    return super.createHttpClient(context ?? _context);
  }
}
