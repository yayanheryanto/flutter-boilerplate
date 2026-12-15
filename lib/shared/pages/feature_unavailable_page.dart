import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/constants/app_animations.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/constants/images.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Halaman untuk fitur yang belum tersedia (mis. kategori Elektronik di
/// dashboard): gambar, judul, dan deskripsi.
///
/// Dibuka lewat `AppRoutes.featureUnavailable`; [title] app bar bisa diisi
/// lewat query `?title=…`.
class FeatureUnavailablePage extends StatelessWidget {
  final String? title;

  const FeatureUnavailablePage({super.key, this.title});

  @override
  Widget build(BuildContext context) {
    return AppScaffoldWrapper(
      backgroundColor: AppColors.white,
      appBar: AppPageBar(title: title ?? ''),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacings.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Ukuran tetap (rasio kanvas animasi 400x350) agar teks tidak
                // bergeser.
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: AspectRatio(
                    aspectRatio: 400 / 350,
                    // Animasi berulang; bila gagal dimuat, kembali ke gambar.
                    child: Lottie.asset(
                      AppAnimations.featureUnavailable,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const AppImage(
                        src: Images.featureUnavailable,
                        fit: BoxFit.contain,
                        defaultRadius: AppRadius.lg,
                        errorWidget: Icon(
                          Icons.construction_rounded,
                          size: 96,
                          color: AppColors.neutral400,
                        ),
                      ),
                    ),
                  ),
                ),
                const AppSpacer.lg(),
                const AppText(
                  'Fitur ini belum tersedia',
                  variant: AppTextVariant.titleMedium,
                  fontWeight: FontWeight.w700,
                  textAlign: TextAlign.center,
                ),
                const AppSpacer.xs(),
                const AppText(
                  'Tunggu pembaharuan dari kami',
                  color: AppColors.neutral500,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
