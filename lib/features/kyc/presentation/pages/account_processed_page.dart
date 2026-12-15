import 'package:emas/core/constants/app_animations.dart';
import 'package:emas/core/constants/app_elevations.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/images.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

class AccountProcessedPage extends StatelessWidget {
  const AccountProcessedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _AccountProcessedPageContent();
  }
}

class _AccountProcessedPageContent extends StatelessWidget {
  const _AccountProcessedPageContent();

  @override
  Widget build(BuildContext context) {
    // Back (app bar & HP) → Beranda.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.dashboard);
      },
      child: AppScaffoldWrapper(
        backgroundColor: AppColors.white,
        appBar: AppPageBar(
          title: 'Verifikasi Akun',
          elevation: AppElevations.xs,
          onBack: () => context.go(AppRoutes.dashboard),
        ),
        body: SafeArea(
          top: false,
          child: Container(
            margin: const EdgeInsets.all(AppSpacings.md),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                // Ilustrasi beranimasi (berulang); gagal dimuat → frame diamnya.
                Lottie.asset(
                  AppAnimations.accountVerified,
                  width: 207,
                  height: 196,
                  errorBuilder: (_, _, _) => AppImage(
                    src: Images.accountVerified,
                    width: 207,
                    height: 196,
                    fit: BoxFit.contain,
                  ),
                ),
                const AppSpacer.lg(),
                const AppText(
                  'Verifikasi Akun Anda',
                  variant: AppTextVariant.titleLarge,
                  fontWeight: FontWeight.w600,
                ),
                const AppText(
                  'Berhasil',
                  variant: AppTextVariant.titleLarge,
                ),
                const AppSpacer.lg(),
                const AppText(
                  'Akun Anda sudah terverifikasi.',
                  textAlign: TextAlign.center,
                ),
                const AppText(
                  'Sekarang Anda bisa mengikuti lelang.',
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                AppButton(
                  label: 'Kembali ke Beranda',
                  onPressed: () {
                    context.go(AppRoutes.login);
                    // _onSubmit
                  },
                  borderRadius: 25,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
