import 'package:material_ui/material_ui.dart';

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
                // Ukuran tetap (gambar persegi) agar teks tidak bergeser saat
                // gambar selesai dimuat.
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Image.asset(
                      Images.featureUnavailable,
                      fit: BoxFit.contain,
                      // Skeleton sampai frame pertama gambar siap (decode).
                      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                        if (wasSynchronouslyLoaded || frame != null) return child;
                        return const SkeletonBox(
                          width: double.infinity,
                          height: double.infinity,
                          borderRadius: AppRadius.lg,
                        );
                      },
                      // Cadangan bila file gambar belum ada di assets.
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.construction_rounded,
                        size: 96,
                        color: AppColors.neutral400,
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
                  variant: AppTextVariant.bodyMedium,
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
