import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/constants/app_elevations.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Pembelian NPL Berhasil — dibuka dari Cara Pembayaran setelah tagihan
/// `paid`. Halaman sederhana tanpa request; nomor NPL dilihat di tab
/// NPL Aktif.
///
/// - "Lihat NPL Aktif" → dashboard tab NPL, sub-tab NPL Aktif
/// - "Kembali ke Beranda" / back → dashboard
class BuyNplSuccessPage extends StatelessWidget {
  const BuyNplSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.dashboard);
      },
      child: AppScaffoldWrapper(
        backgroundColor: AppColors.white,
        appBar: const AppPageBar(title: 'Beli NPL', showBackButton: false, elevation: AppElevations.xs),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacings.md),
            child: Column(
              children: [
                const Spacer(),
                const Icon(Icons.check_circle_rounded, size: 88, color: AppColors.success500),
                const SizedBox(height: AppSpacings.md),
                const AppText(
                  'Pembelian NPL Berhasil',
                  variant: AppTextVariant.titleLarge,
                  fontWeight: FontWeight.w700,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacings.xs),
                const AppText(
                  'Nomor NPL Anda sudah terbit dan bisa dilihat di menu NPL Aktif. '
                  'Gunakan nomor tersebut saat menekan Ikut Lelang.',
                  textAlign: TextAlign.center,
                  color: AppColors.textSecondary,
                ),
                const Spacer(),
                AppButton(
                  label: 'Lihat NPL Aktif',
                  borderRadius: AppRadius.full,
                  onPressed: () => context.go(
                    Uri(path: AppRoutes.dashboard, queryParameters: {'tab': 'npl', 'npl_tab': 'active'}).toString(),
                  ),
                ),
                const SizedBox(height: AppSpacings.sm),
                AppButton(
                  label: 'Kembali ke Beranda',
                  variant: AppButtonVariant.outlined,
                  borderRadius: AppRadius.full,
                  onPressed: () => context.go(AppRoutes.dashboard),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
