import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'package:emas/core/utils/app_logger.dart';

/// Root CA tambahan yang dipercaya aplikasi, di luar bawaan sistem.
///
/// Root CA baru (mis. DigiCert TLS RSA4096 Root G5, ISRG Root X2, GlobalSign
/// R46, Sectigo R46) belum ada di trust store Android 13 ke bawah, sehingga
/// koneksi HTTPS ke server yang rantainya berujung di root itu gagal dengan
/// `HandshakeException`. `additional_roots.pem` berisi 14 root yang
/// mungkin dipakai server aplikasi (backend, Let's Encrypt, AWS, Google,
/// GlobalSign, Sectigo) dan belum ada di sebagian perangkat Android 7.0–13.
abstract final class TrustedCertificates {
  static final RegExp _pemBlock = RegExp(
    r'-----BEGIN CERTIFICATE-----[\s\S]+?-----END CERTIFICATE-----',
  );

  static const List<String> assets = [
    'assets/certs/DigiCertTLSRSA4096RootG5.crt.pem',
    'assets/certs/additional_roots.pem',
  ];

  /// Pasang root CA tambahan untuk semua `HttpClient` `dart:io` di aplikasi:
  /// Dio (termasuk Dio refresh token), `cached_network_image`, dan
  /// `SvgPicture.network`. Panggil sekali di `bootstrap()` sebelum request pertama.
  ///
  /// Root bawaan sistem tetap dipercaya (`withTrustedRoots: true`), jadi ini
  /// menambah, bukan membatasi (bukan certificate pinning).
  static Future<void> install() async {
    final context = SecurityContext(withTrustedRoots: true);

    for (final asset in assets) {
      final pem = await rootBundle.loadString(asset);
      // Dipasang satu per satu: bila satu sertifikat ditolak (mis. sudah ada
      // di trust store sistem), sertifikat lain dalam file tetap terpasang.
      for (final cert in _pemBlock.allMatches(pem)) {
        try {
          context.setTrustedCertificatesBytes(utf8.encode(cert.group(0)!));
        } on TlsException catch (e) {
          AppLogger.w('Sertifikat di $asset dilewati: ${e.message}', tag: 'TrustedCertificates');
        }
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
