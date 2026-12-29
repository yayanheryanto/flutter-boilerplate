class Constants {
  Constants._();

  // API
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;
  static const int sendTimeout = 30000;

  /// `sendTimeout` untuk unggahan besar (foto KTP base64); lihat
  /// `UploadTimeoutInterceptor`.
  static const int uploadSendTimeout = 60000;

  // Hive boxes
  static const String authBox = 'auth_box';
  static const String settingsBox = 'settings_box';
  static const String cacheBox = 'cache_box';

  // Hive keys
  static const String tokenKey = 'token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user';
  static const String deviceIdKey = 'device_id';
  static const String socketHubTokenKey = 'socket_hub_token';

  // Shared Prefs keys
  static const String themeKey = 'theme_mode';
  static const String localeKey = 'locale';
  static const String onboardingKey = 'onboarding_done';

  // Pagination
  static const int defaultPageSize = 20;
  static const int defaultPage = 1;

  // Cache duration
  static const Duration cacheDuration = Duration(hours: 1);

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Image quality
  static const int imageQuality = 80;
  static const int maxImageWidth = 1920;
}
