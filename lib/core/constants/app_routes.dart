class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String otp = '/otp';
  static const String idCardGuide = '/id-card-guide';
  static const String idCardVerification = '/id-card-verification';
  static const String taxIdVerification = '/tax-id-verification';
  static const String cameraPick = '/camera-pick';

  /// Kamera foto KTP dengan bingkai panduan; `pop` → `File?` hasil potongan.
  static const String ktpCamera = '/ktp-camera';
  static const String addressVerification = '/address-verification';
  static const String bankVerification = '/bank-verification';
  static const String accountProcessed = '/account-processed';
  static const String changePassword = '/change-password';
  static const String inputOldPassword = '/input-old-password';
  static const String confirmationVerification = '/confirmation-verification';
  static const String dashboard = '/dashboard';

  /// Server tidak bisa dihubungi saat aplikasi dibuka (`GET /health` gagal).
  static const String serverUnavailable = '/server-unavailable';

  /// Uji coba WebSocket SocketHub (dev saja).
  static const String streamTest = '/stream-test';

  /// Param: :slug  (nilai `AuctionCategory.slug` dari fitur auction)
  static const categoryDetail = '/dashboard/category/:slug';
  static String category(String slug) => '/dashboard/category/$slug';

  static const String profile = '/profile';
  static const String profileSettings = '/profile-settings';
  static const String joinAuction = '/join-auction';
  static const String auctionList = '/auction-list';

  /// Daftar lelang per jenis produk (`MM4` mobil, `MM2` motor, `all`) dan
  /// opsional per status (`live` / `upcoming`, dari "Lihat Semua" Ikut Lelang).
  static String auctionListPath({String? productId, String? status}) => Uri(
        path: auctionList,
        queryParameters: {
          'product_id': ?productId,
          'status': ?status,
        },
      ).toString().replaceFirst(RegExp(r'\?$'), '');
  /// Detail lelang. Pakai [auctionDetailPath] untuk navigasi.
  static const String auctionDetail = '/auction-detail/:auctionId';

  static String auctionDetailPath(String auctionId) => '/auction-detail/${Uri.encodeComponent(auctionId)}';
  /// Room lelang live. Pakai [liveAuctionPath] untuk navigasi.
  static const String liveAuction = '/live-auction/:auctionId';
  static String liveAuctionPath(String auctionId) => '/live-auction/${Uri.encodeComponent(auctionId)}';
  static const String settings = '/settings';
  static const String buyNplDetail = '/buy-npl-detail';
  static const String buyNplConfirmation = '/buy-npl-confirmation';
  static const String notifications = '/notifications';

  /// Detail notifikasi. Pakai [notificationDetailPath] untuk navigasi.
  static const String notificationDetail = '/notifications/:id';
  static String notificationDetailPath(String id) => '/notifications/$id';

  /// Halaman "Fitur ini belum tersedia". Pakai [featureUnavailablePath].
  static const String featureUnavailable = '/feature-unavailable';
  static String featureUnavailablePath({String? title}) =>
      title == null ? featureUnavailable : '$featureUnavailable?title=${Uri.encodeQueryComponent(title)}';
  static const String uiDemo = '/ui-demo';

  static const String payment = '/payment';
  static const String paymentGuide = '/payment-guide';

  /// Pembayaran berhasil (NPL, pelunasan, …); `?type={reference.type}`.
  static const String paymentSuccess = '/payment-success';

  static const String buyNpl = '/buy-npl';

  /// Detail promo. Pakai [promoDetailPath] untuk navigasi.
  static const String promoDetail = '/promo/:id';
  static String promoDetailPath(String id) => '/promo/$id';

  /// Daftar semua artikel ("Lihat Semua" di dashboard).
  static const String articleList = '/articles';

  /// Detail artikel. Pakai [articleDetailPath] untuk navigasi.
  static const String articleDetail = '/article/:id';
  static String articleDetailPath(String id) => '/article/$id';
}
