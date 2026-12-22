import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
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
                          Container(
                            width: 120,
                            height: 120,
                            decoration: const BoxDecoration(
                              color: AppColors.neutral100,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.cloud_off_rounded,
                              size: 56,
                              color: AppColors.neutral400,
                            ),
                          ),
                          const AppSpacer.lg(),
                          const AppText(
                            'Server sedang gangguan',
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
                  isExpanded: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
