import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/core/utils/app_form_utils.dart';
import 'package:emas/features/auth/data/datasources/auth_endpoints.dart';

/// Backend palsu untuk endpoint auth yang **belum** ada di backend asli
/// (lupa password). Login, register, OTP register, refresh, dan logout
/// langsung ke backend asli (`AppConfig.baseUrl`) walau `useMock` aktif.
///
/// Akun demo di bawah hanya berlaku untuk alur lupa password mock.
///
/// Skenario uji lupa password (lihat juga `docs/api/auth.md`):
/// - Nomor belum terdaftar → 404; [serverErrorPhone] → 500;
///   [otpErrorPhone] → 503
/// - OTP `123456` → benar; OTP lain → 422 `OTP_INVALID`;
///   OTP `000000` → 422 `OTP_EXPIRED`; kirim ulang maksimal 3x → 429
/// - Password baru sama dengan yang lama → 422; reset token sekali pakai,
///   berlaku 10 menit → 422 `RESET_TOKEN_EXPIRED`
///
/// State disimpan di memori, hilang saat aplikasi di-restart.
class AuthMockApi {
  static const validOtp = '123456';
  static const expiredOtp = '000000';
  static const serverErrorPhone = '081299999999';
  static const otpErrorPhone = '081288888888';

  /// Akun demo yang sudah aktif — bisa langsung login.
  static const demoPhone = '081234567890';
  static const demoPassword = 'Rahasia123';

  /// Akun demo yang sudah verifikasi akun (KYC) — kartu verifikasi di
  /// dashboard disembunyikan, profil lengkap.
  static const verifiedPhone = '081222222222';

  /// Akun demo yang belum verifikasi OTP — login → 403.
  static const unverifiedPhone = '081211111111';

  /// Akun demo yang dibekukan — login dengan [demoPassword] → 403.
  static const suspendedPhone = '081233333333';

  /// Akun demo terverifikasi yang dibekukan setelah login: login berhasil,
  /// `account_status` suspended di `GET /profile` → menu lelang diblok.
  static const suspendedVerifiedPhone = '081255555555';

  static const _maxResend = 3;
  static const _otpTtl = 300;
  static const _resendCooldown = 60;
  static const _resetTokenTtl = Duration(minutes: 10);

  /// Akun terdaftar (demo + hasil register), key = nomor HP.
  final Map<String, _MockUser> _users = {
    demoPhone: _MockUser(
      id: 'usr_demo',
      name: 'Pengguna Demo',
      phone: demoPhone,
      email: 'demo@emas.id',
      password: demoPassword,
      createdAt: DateTime(2026),
    )..isVerified = true,
    verifiedPhone: _MockUser(
      id: 'usr_verified',
      name: 'John Doe',
      phone: verifiedPhone,
      email: 'test@gmail.com',
      password: demoPassword,
      createdAt: DateTime(2026),
    )..isVerified = true,
    unverifiedPhone: _MockUser(
      id: 'usr_unverified',
      name: 'Belum Verifikasi',
      phone: unverifiedPhone,
      email: 'belum@emas.id',
      password: demoPassword,
      createdAt: DateTime(2026),
    ),
    suspendedPhone: _MockUser(
      id: 'usr_suspended',
      name: 'Akun Dibekukan',
      phone: suspendedPhone,
      email: 'beku@emas.id',
      password: demoPassword,
      createdAt: DateTime(2026),
    )
      ..isVerified = true
      ..isSuspended = true,
    suspendedVerifiedPhone: _MockUser(
      id: 'usr_verified_suspended',
      name: 'Terverifikasi Dibekukan',
      phone: suspendedVerifiedPhone,
      email: 'beku.verified@emas.id',
      password: demoPassword,
      createdAt: DateTime(2026),
    )..isVerified = true,
  };

  /// Sesi OTP aktif, key = verification_id.
  final Map<String, _OtpSession> _sessions = {};

  /// Reset token aktif, key = token, value = nomor HP & kedaluwarsa.
  final Map<String, _ResetToken> _resetTokens = {};

  List<MockRoute> get routes => [
        MockRoute.post(AuthEndpoints.resendOtp, _resendOtp),
        MockRoute.post(AuthEndpoints.forgotPassword, _forgotPassword),
        MockRoute.post(AuthEndpoints.verifyResetOtp, _verifyResetOtp),
        MockRoute.post(AuthEndpoints.resetPassword, _resetPassword),
      ];

  /// Aturan kode OTP yang sama untuk verifikasi register & lupa password.
  /// `null` → kode benar.
  MockResponse? _checkOtpCode(String code) {
    if (code == expiredOtp) {
      return MockResponse.error(
        422,
        'Kode OTP anda sudah kadaluarsa. Silahkan kirim ulang kode OTP',
        code: 'OTP_EXPIRED',
        errors: {
          'otp_code': ['Kode OTP anda sudah kadaluarsa'],
        },
      );
    }
    if (code != validOtp) {
      return MockResponse.error(
        422,
        'Kode OTP anda belum sesuai. Silahkan kirim ulang kode OTP',
        code: 'OTP_INVALID',
        errors: {
          'otp_code': ['Kode OTP anda belum sesuai'],
        },
      );
    }
    return null;
  }

  MockResponse _resendOtp(MockRequest req) {
    final id = req.body['verification_id'] as String? ?? '';
    final session = _sessions[id];

    if (session == null) {
      return MockResponse.error(404, 'Sesi verifikasi tidak ditemukan, silakan minta OTP lagi');
    }
    if (session.resendCount >= _maxResend) {
      return MockResponse.error(429, 'Batas kirim ulang OTP tercapai, coba lagi nanti');
    }

    session.resendCount++;
    return MockResponse.ok(_challengeJson(id, session.phone));
  }

  MockResponse _forgotPassword(MockRequest req) {
    final phone = (req.body['phone'] as String? ?? '').trim();

    if (!RegExp(r'^08\d{7,13}$').hasMatch(phone)) {
      return MockResponse.error(
        422,
        'Nomor handphone tidak valid',
        errors: {
          'phone': ['Nomor handphone tidak valid'],
        },
      );
    }
    if (phone == serverErrorPhone) {
      return MockResponse.error(500, 'Terjadi kesalahan pada server');
    }
    if (phone == otpErrorPhone) {
      return MockResponse.error(
        503,
        'Layanan SMS sedang gangguan, coba kirim ulang',
        code: 'OTP_DELIVERY_FAILED',
      );
    }
    if (!_users.containsKey(phone)) {
      return MockResponse.error(404, 'Nomor ponsel tidak terdaftar!', code: 'PHONE_NOT_REGISTERED');
    }

    final id = 'rst_otp_${DateTime.now().millisecondsSinceEpoch}';
    _sessions[id] = _OtpSession(phone: phone, purpose: 'forgot_password');
    return MockResponse.ok(_challengeJson(id, phone));
  }

  MockResponse _verifyResetOtp(MockRequest req) {
    final id = req.body['verification_id'] as String? ?? '';
    final code = req.body['otp_code'] as String? ?? '';
    final session = _sessions[id];

    if (session == null || session.purpose != 'forgot_password') {
      return MockResponse.error(404, 'Sesi verifikasi tidak ditemukan, silakan minta OTP lagi');
    }
    final codeError = _checkOtpCode(code);
    if (codeError != null) return codeError;

    _sessions.remove(id);
    final token = 'rst_${DateTime.now().millisecondsSinceEpoch}';
    _resetTokens[token] = _ResetToken(
      phone: session.phone,
      expiresAt: DateTime.now().add(_resetTokenTtl),
    );
    return MockResponse.ok({
      'reset_token': token,
      'expires_in': _resetTokenTtl.inSeconds,
    });
  }

  MockResponse _resetPassword(MockRequest req) {
    final token = req.body['reset_token'] as String? ?? '';
    final password = req.body['password'] as String? ?? '';
    final confirmation = req.body['password_confirmation'] as String? ?? '';

    final reset = _resetTokens[token];
    final user = reset == null ? null : _users[reset.phone];
    if (reset == null || user == null || DateTime.now().isAfter(reset.expiresAt)) {
      _resetTokens.remove(token);
      return MockResponse.error(
        422,
        'Sesi reset password sudah berakhir, silakan ulangi dari awal',
        code: 'RESET_TOKEN_EXPIRED',
      );
    }

    final errors = <String, List<String>>{
      if (!AppValidators.isStrongPassword(password))
        'password': [AppValidators.strongPasswordMessage]
      else if (password == user.password)
        'password': ['Password baru tidak boleh sama dengan password lama'],
      if (confirmation != password) 'password_confirmation': ['Konfirmasi password tidak sama'],
    };
    if (errors.isNotEmpty) {
      return MockResponse.error(422, errors.values.first.first, errors: errors);
    }

    _resetTokens.remove(token);
    user.password = password;
    // Reset password membuka kunci login yang sedang berlaku.

    return const MockResponse.ok({'message': 'Password berhasil diubah'});
  }

  Map<String, dynamic> _challengeJson(String id, String phone) => {
        'verification_id': id,
        'destination': _mask(phone),
        'expires_in': _otpTtl,
        'resend_in': _resendCooldown,
      };

  String _mask(String phone) {
    if (phone.length <= 6) return phone;
    return '${phone.substring(0, 2)}${'*' * (phone.length - 6)}${phone.substring(phone.length - 4)}';
  }
}

class _MockUser {
  final String id;
  final String name;
  final String phone;
  final String email;
  String password;
  final DateTime createdAt;
  bool isVerified = false;
  bool isSuspended = false;

  /// Device terakhir yang dipakai login (hanya disimpan di mock).
  String? lastDeviceId;

  _MockUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.password,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'user_id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'status': isVerified ? 'active' : 'pending_verification',
        'created_at': createdAt.toIso8601String(),
      };
}

class _OtpSession {
  final String phone;

  /// `register` | `forgot_password` — verify endpoint harus cocok.
  final String purpose;
  int resendCount = 0;

  _OtpSession({required this.phone, required this.purpose});
}

class _ResetToken {
  final String phone;
  final DateTime expiresAt;

  _ResetToken({required this.phone, required this.expiresAt});
}
