import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/config/app_config.dart';
import 'package:emas/core/constants/app_animations.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/constants/images.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/services/health_service.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Ditampilkan saat aplikasi dibuka dan server tidak bisa dihubungi
/// (`GET /health` gagal). "Coba Lagi" mengecek ulang; berhasil → masuk ke
/// alur biasa (login, atau dashboard bila sesi masih ada).
class ServerUnavailablePage extends StatefulWidget {
  const ServerUnavailablePage({super.key});

  @override
  State<ServerUnavailablePage> createState() => _ServerUnavailablePageState();
}

class _ServerUnavailablePageState extends State<ServerUnavailablePage> {
  bool _isChecking = false;

  Future<void> _retry() async {
    setState(() => _isChecking = true);
    final isUp = await getIt<HealthService>().check();
    if (!mounted) return;
    setState(() => _isChecking = false);

    if (isUp) {
      context.go(AppRoutes.login);
    } else {
      AppToast.error('Server masih belum bisa dihubungi. Coba lagi nanti.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AppScaffoldWrapper(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacings.lg),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Ukuran tetap (rasio kanvas animasi) agar teks
                          // tidak bergeser saat animasi dimuat.
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 320),
                            child: AspectRatio(
                              aspectRatio: 2418 / 1600,
                              // Gagal dimuat → frame diamnya (PNG).
                              child: Lottie.asset(
                                AppAnimations.serverUnavailable,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => AppImage(
                                  src: Images.serverUnavailable,
                                  fit: BoxFit.contain,
                                  errorWidget: const Icon(
                                    Icons.cloud_off_rounded,
                                    size: 96,
                                    color: AppColors.neutral400,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const AppSpacer.lg(),
                          const AppText(
                            'Yah, Ada Gangguan Sebentar',
                            variant: AppTextVariant.titleMedium,
                            fontWeight: FontWeight.w700,
                            textAlign: TextAlign.center,
                          ),
                          const AppSpacer.xs(),
                          const AppText(
                            'Kami sedang memperbaikinya. Silakan coba beberapa saat lagi.',
                            color: AppColors.neutral500,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                AppButton(
                  label: 'Coba Lagi',
                  onPressed: _isChecking ? null : _retry,
                  isLoading: _isChecking,
                ),
                // Uji coba WebSocket; tidak tampil di stag/prod.
                if (AppConfig.isDev) ...[
                  const AppSpacer.sm(),
                  AppButton(
                    label: 'Stream',
                    variant: AppButtonVariant.outlined,
                    onPressed: () => unawaited(context.push(AppRoutes.streamTest)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
