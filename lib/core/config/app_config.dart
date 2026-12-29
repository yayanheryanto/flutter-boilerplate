import 'package:emas/core/config/env.dart';

class AppConfig {
  AppConfig._();

  static late Environment _environment;
  static late String _defaultBaseUrl;
  static late String _baseUrl;
  static late String _fileBaseUrl;
  static late String _appName;
  static late String _apiKey;
  static late bool _isFirebaseEnabled;
  static late bool _isLoggingEnabled;
  static late LogLevel _logLevel;
  static late bool _useMock;
  static late bool _checkServerHealth;

  /// Override mock lewat `--dart-define=USE_MOCK=true|false`.
  /// Kosong = ikuti default environment di [initialize].
  static const String _useMockOverride = String.fromEnvironment('USE_MOCK');

  static void initialize(Environment env) {
    _environment = env;

    switch (env) {
      case Environment.dev:
        // Backend lokal (FastAPI) di jaringan kantor; HP/emulator harus satu
        // jaringan. Path `/api/v1` bagian dari base URL.
        _defaultBaseUrl = 'http://192.168.17.220:8000/api/v1';
        _fileBaseUrl = 'https://api.megafinance.co.id/tmp/mfast-uat';
        _apiKey = 'a1c7e9f3b2d4e6f8091a2b3c4d5e6f70';
        _appName = '[DEV] Emas';
        _isFirebaseEnabled = false;
        _isLoggingEnabled = true;
        _logLevel = LogLevel.verbose;
        _useMock = true;
        _checkServerHealth = true;
      case Environment.stag:
        _defaultBaseUrl = 'https://api-staging.example.com/api/v1';
        _fileBaseUrl = 'https://api-staging.example.com/tmp'; // TODO: alamat file UAT
        _apiKey = ''; // TODO: apikey staging
        _appName = '[STG] Emas';
        _isFirebaseEnabled = true;
        _isLoggingEnabled = true;
        _logLevel = LogLevel.debug;
        _useMock = true; // TODO: false begitu backend staging tersedia
        _checkServerHealth = false; // TODO: true begitu backend staging tersedia
      case Environment.prod:
        _defaultBaseUrl = 'https://api.example.com/api/v1';
        _fileBaseUrl = 'https://api.example.com/tmp'; // TODO: alamat file production
        _apiKey = ''; // TODO: apikey production (jangan di-commit; pakai CI secret)
        _appName = 'Emas';
        _isFirebaseEnabled = true;
        _isLoggingEnabled = false;
        _logLevel = LogLevel.error;
        _useMock = false;
        _checkServerHealth = false; // TODO: true begitu backend production tersedia
    }
    _baseUrl = _defaultBaseUrl;
  }

  /// Base URL untuk sesi ini (dari Remote Config, lihat `setupRemoteConfig`).
  static void setBaseUrl(String url) => _baseUrl = url;

  static Environment get environment => _environment;
  /// Base URL API yang dipakai sesi ini: Remote Config `base_url`, atau
  /// [defaultBaseUrl] per environment.
  static String get baseUrl => _baseUrl;

  /// URL WebSocket, diturunkan dari [baseUrl]: `https://host` → `wss://host/ws`.
  static String get socketUrl {
    final base = Uri.parse(_baseUrl);
    return base.replace(scheme: base.scheme == 'http' ? 'ws' : 'wss', path: '/ws').toString();
  }

  /// SocketHub lokal untuk halaman uji coba Stream (dev saja).
  static const String socketHubUrl = 'ws://192.168.16.227:9997/ws';

  /// Base URL bawaan environment (default Remote Config `base_url`).
  static String get defaultBaseUrl => _defaultBaseUrl;
  static String get appName => _appName;

  /// `true` → saat aplikasi dibuka, `GET /health` dicek dulu; server mati →
  /// halaman "Yah, Ada Gangguan Sebentar".
  static bool get checkServerHealth => _checkServerHealth;

  /// Health check di root host (bukan di bawah `/api/v1`):
  /// `http://host:8000/api/v1` → `http://host:8000/health`.
  static String get healthUrl => Uri.parse(_baseUrl).replace(path: '/health', query: null).toString();

  /// Alamat dasar file/gambar yang path-nya dikirim backend, mis.
  /// `ktp_image_path` di `GET /auth/me`. Berbeda per environment.
  static String get fileBaseUrl => _fileBaseUrl;

  /// URL lengkap untuk [path] dari backend. Kosong → `null`; yang sudah
  /// berupa URL dikembalikan apa adanya.
  static String? fileUrl(String path) {
    if (path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return Uri.encodeFull('$_fileBaseUrl${path.startsWith('/') ? '' : '/'}$path');
  }

  /// Header `apikey` yang wajib dikirim ke setiap request backend.
  static String get apiKey => _apiKey;
  static bool get isFirebaseEnabled => _isFirebaseEnabled;
  static bool get isLoggingEnabled => _isLoggingEnabled;
  static LogLevel get logLevel => _logLevel;

  /// `true` → request yang punya handler mock dijawab oleh `MockInterceptor`
  /// tanpa menyentuh jaringan. Request tanpa handler tetap ke [baseUrl].
  static bool get useMock => switch (_useMockOverride) {
        'true' => true,
        'false' => false,
        _ => _useMock,
      };

  static bool get isDev => _environment == Environment.dev;
  static bool get isStaging => _environment == Environment.stag;
  static bool get isProd => _environment == Environment.prod;
}

enum LogLevel { verbose, debug, info, warning, error }
