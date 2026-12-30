import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/services/health_service.dart';
import 'package:emas/core/utils/navigator_key.dart';
import 'package:emas/app/router/npl_extra.dart';
import 'package:emas/app/router/user_profile_extra.dart';
import 'package:emas/features/npl/domain/entities/npl_cart_item.dart';
import 'package:emas/features/auction/presentation/routes/auction_routes.dart';
import 'package:emas/features/auth/domain/usecases/auth/get_cached_usecase.dart';
import 'package:emas/features/auth/presentation/routes/auth_routes.dart';
import 'package:emas/features/dashboard/presentation/routes/dashboard_routes.dart';
import 'package:emas/features/kyc/domain/entities/account_type.dart';
import 'package:emas/features/kyc/presentation/routes/kyc_routes.dart';
import 'package:emas/features/live_auction/presentation/routes/live_auction_routes.dart';
import 'package:emas/features/npl/presentation/routes/npl_routes.dart';
import 'package:emas/features/payment/presentation/routes/payment_routes.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';
import 'package:emas/features/profile/presentation/routes/profile_routes.dart';
import 'package:emas/features/promo/presentation/routes/promo_routes.dart';
import 'package:emas/features/article/presentation/routes/article_routes.dart';
import 'package:emas/features/inbox/presentation/routes/inbox_routes.dart';
import 'package:emas/features/stream_test/presentation/routes/stream_test_routes.dart';
import 'package:emas/shared/pages/feature_unavailable_page.dart';
import 'package:emas/shared/pages/server_unavailable_page.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';

/// Router aplikasi. Setiap fitur mendefinisikan route-nya sendiri di
/// `features/<fitur>/presentation/routes/`; kelas ini hanya menggabungkan.
///
/// Menambah fitur baru: buat `<fitur>_routes.dart`, lalu tambahkan ke
/// daftar `routes` di bawah — tidak perlu menyentuh fitur lain.
@singleton
class AppRouter {
  final GetCachedAuthUseCase _getCachedAuth;
  final HealthService _health;

  late final GoRouter router;

  AppRouter(this._getCachedAuth, this._health) {
    router = GoRouter(
      // Shares the same navigatorKey used by AppToast, AppPopover, etc.
      navigatorKey: AppNavigator.navigatorKey,
      initialLocation: AppRoutes.login,
      debugLogDiagnostics: true,
      extraCodec: const _AppExtraCodec(),
      routes: [
        ...authRoutes,
        ...kycRoutes,
        ...dashboardRoutes,
        ...auctionRoutes,
        ...liveAuctionRoutes,
        ...nplRoutes,
        ...paymentRoutes,
        ...profileRoutes,
        ...promoRoutes,
        ...articleRoutes,
        ...inboxRoutes,
        ...streamTestRoutes,
        GoRoute(
          path: AppRoutes.featureUnavailable,
          name: 'feature-unavailable',
          builder: (context, state) => FeatureUnavailablePage(title: state.uri.queryParameters['title']),
        ),
        GoRoute(
          path: AppRoutes.serverUnavailable,
          name: 'server-unavailable',
          builder: (context, state) => const ServerUnavailablePage(),
        ),

        // TODO: ganti placeholder dengan halaman sungguhan.
        GoRoute(
          path: AppRoutes.profile,
          name: 'profile',
          builder: (context, state) => const _PlaceholderPage(title: 'Profile'),
        ),
        GoRoute(
          path: AppRoutes.settings,
          name: 'settings',
          builder: (context, state) => const _PlaceholderPage(title: 'Settings'),
        ),
      ],

      errorBuilder: (context, state) => _ErrorPage(error: state.error),

      redirect: (context, state) async {
        // Server mati saat aplikasi dibuka (cek `GET /health` di `bootstrap`) →
        // halaman gangguan sampai "Coba Lagi" berhasil.
        if (_health.isServerDown) {
          // Halaman Stream (dev) dibuka dari halaman gangguan.
          const allowed = {AppRoutes.serverUnavailable, AppRoutes.streamTest};
          return allowed.contains(state.matchedLocation) ? null : AppRoutes.serverUnavailable;
        }
        // Sudah login → jangan tampilkan halaman login. Dicek di sini (bukan di
        // halaman login) supaya saat aplikasi dibuka router langsung membangun
        // dashboard tanpa halaman login sempat terlihat.
        if (state.matchedLocation == AppRoutes.login && await _hasValidSession()) {
          return AppRoutes.dashboard;
        }
        // TODO: guard sebaliknya (halaman yang butuh login → /login bila belum
        // login) setelah semua alur masuk/keluar memakai sesi sungguhan.
        return null;
      },
    );
  }

  /// Sesi tersimpan di Hive dan token belum kedaluwarsa.
  Future<bool> _hasValidSession() async {
    final result = await _getCachedAuth();
    final auth = result.getOrElse((_) => null);
    return auth != null && !auth.isTokenExpired;
  }
}

class _AppExtraCodec extends Codec<Object?, Object?> {
  const _AppExtraCodec();

  @override
  Converter<Object?, Object?> get encoder => const _AppExtraEncoder();

  @override
  Converter<Object?, Object?> get decoder => const _AppExtraDecoder();
}

class _AppExtraEncoder extends Converter<Object?, Object?> {
  const _AppExtraEncoder();

  @override
  Object? convert(Object? input) {
    if (input == null) return null;

    if (input is AccountType) {
      return {'__type': 'AccountType', 'value': input.name};
    }

    if (input is UserProfile) return UserProfileExtra.encode(input);
    if (input is List<NplCartItem>) return NplExtra.encodeCart(input);

    if (input is Map<String, dynamic>) return input;
    if (input is String || input is int || input is double || input is bool) {
      return input;
    }

    return input;
  }
}

class _AppExtraDecoder extends Converter<Object?, Object?> {
  const _AppExtraDecoder();

  @override
  Object? convert(Object? input) {
    if (input == null) return null;

    if (input is Map<String, dynamic>) {
      final type = input['__type'];

      if (type == 'AccountType') {
        return AccountType.values.byName(input['value'] as String);
      }

      if (type == UserProfileExtra.type) return UserProfileExtra.decode(input);
      if (type == NplExtra.cartType) return NplExtra.decodeCart(input);

      return input;
    }

    return input;
  }
}

class _PlaceholderPage extends StatelessWidget {
  final String title;

  const _PlaceholderPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return AppScaffoldWrapper(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title)),
    );
  }
}

class _ErrorPage extends StatelessWidget {
  final Exception? error;

  const _ErrorPage({this.error});

  @override
  Widget build(BuildContext context) {
    return AppScaffoldWrapper(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Text(error?.toString() ?? '404 — Page not found'),
      ),
    );
  }
}
