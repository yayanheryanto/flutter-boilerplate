import 'package:emas/core/constants/images.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/features/dashboard/presentation/sections/home/auction_schedule_card.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/display/app_display.dart';
import 'package:emas/shared/widgets/skeleton/skeleton_atoms.dart';
import 'package:emas/features/dashboard/presentation/sections/home/category_section.dart';
import 'package:emas/features/promo/presentation/widgets/promo_carousel.dart';
import 'package:emas/features/article/presentation/widgets/article_section.dart';
import 'package:emas/features/dashboard/presentation/sections/home/dashboard_header.dart';
import 'package:emas/shared/widgets/typography/app_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:emas/features/dashboard/presentation/bloc/dashboard/dashboard_cubit.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';

import 'package:emas/features/dashboard/presentation/dummy/home_dummy_data.dart';

class DashboardLayout extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const DashboardLayout({
    super.key,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          const SliverToBoxAdapter(
            child: DashboardHeader(),
          ),
          // Promo dari API (mock) — tap gambar → detail promo.
          const SliverToBoxAdapter(
            child: PromoCarousel(),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacings.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Banner → verification
                  AppSpacer.lg(),

                  // Sesuai kyc_status dari GET /profile.
                  _VerificationBannerSlot(),

                  CategorySection(),

                  // Category → auction header
                  AppSpacer.md(),
                ],
              ),
            ),
          ),

          // ===============================================================
          // JADWAL LELANG HEADER
          // ===============================================================
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacings.md,
              ),
              child: Row(
                children: [
                  // Calendar icon
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.primary500.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Icon(
                      Icons.calendar_month_rounded,
                      size: 18,
                      color: AppColors.primary500,
                    ),
                  ),

                  const AppSpacer.sm(horizontal: true),

                  // Title
                  const AppText(
                    'Jadwal Lelang',
                    variant: AppTextVariant.titleSmall,
                    fontWeight: FontWeight.bold,
                  ),

                  const Spacer(),

                  // See all
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      // TODO: Navigate to all auction schedules.
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 8,
                      ),
                      child: AppText(
                        'Lihat Semua',
                        variant: AppTextVariant.bodySmall,
                        fontWeight: FontWeight.w500,
                        color: AppColors.info500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ===============================================================
          // JADWAL LELANG CARDS
          // ===============================================================
          SliverToBoxAdapter(
            child: Column(
              children: [
                const AppSpacer.sm(),
                SizedBox(
                  height: 110, // tetap sebagai tinggi area ListView
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacings.md,
                    ),
                    itemCount: dummyAuctionSchedule.length,
                    itemBuilder: (_, index) {
                      return AuctionScheduleCard(
                        data: dummyAuctionSchedule[index],
                      );
                    },
                  ),
                ),
                const AppSpacer.lg(),
              ],
            ),
          ),

          // ===============================================================
          // ARTIKEL
          // ===============================================================
          const SliverToBoxAdapter(child: ArticleSection()),
        ],
      ),
    );
  }
}

// ===========================================================================
// VERIFICATION BANNER
// ===========================================================================

/// Kartu status verifikasi akun (dari `GET /profile` → `kyc_status`) + jarak
/// di bawahnya:
/// - memuat & belum ada cache → skeleton
/// - `unverified` → "Verifikasi Akun Sekarang!" + tombol Verifikasi
/// - `pending` → "Verifikasi sedang diproses" (tanpa tombol)
/// - `rejected` → "Verifikasi ditolak" + alasan + tombol Verifikasi Ulang
/// - `verified` / status tidak diketahui → disembunyikan
class _VerificationBannerSlot extends StatelessWidget {
  const _VerificationBannerSlot();

  @override
  Widget build(BuildContext context) {
    final (status, reason, loading) = context.select<DashboardCubit, (KycStatus?, String?, bool)>(
      (bloc) => (bloc.state.kycStatus, bloc.state.kycRejectionReason, bloc.state.isAccountStatusLoading),
    );

    final Widget? banner = switch (status) {
      null when loading => const SkeletonBox(width: double.infinity, height: 74, borderRadius: AppRadius.md),
      KycStatus.unverified => const _VerificationBanner(
          image: true,
          title: 'Verifikasi Akun Sekarang!',
          subtitle: 'Dapatkan banyak keuntungan',
          actionLabel: 'Verifikasi',
        ),
      KycStatus.pending => const _VerificationBanner(
          icon: Icons.hourglass_top_rounded,
          iconColor: AppColors.secondary500,
          title: 'Verifikasi Sedang Diproses',
          subtitle: 'Kami sedang memeriksa data Anda. Hasilnya dikirim lewat notifikasi.',
        ),
      KycStatus.rejected => _VerificationBanner(
          icon: Icons.error_outline_rounded,
          iconColor: AppColors.error500,
          title: 'Verifikasi Ditolak',
          subtitle: (reason?.isNotEmpty ?? false) ? reason! : 'Silakan periksa data Anda dan verifikasi ulang.',
          actionLabel: 'Verifikasi Ulang',
        ),
      _ => null,
    };
    if (banner == null) return const SizedBox.shrink();

    return Column(
      children: [
        banner,
        // Verification → category
        const AppSpacer.md(),
      ],
    );
  }
}

class _VerificationBanner extends StatelessWidget {
  /// Pakai ilustrasi verifikasi (bukan [icon]).
  final bool image;
  final IconData? icon;
  final Color? iconColor;
  final String title;
  final String subtitle;

  /// `null` = tanpa tombol (mis. sedang diproses).
  final String? actionLabel;

  const _VerificationBanner({
    this.image = false,
    this.icon,
    this.iconColor,
    required this.title,
    required this.subtitle,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacings.md,
        vertical: AppSpacings.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
            spreadRadius: 0.3,
          ),
        ],
      ),
      child: Row(
        children: [
          // ===============================================================
          // ILLUSTRATION / ICON
          // ===============================================================
          SizedBox(
            width: 58,
            height: 58,
            child: image
                ? FittedBox(child: AppImage(src: Images.verifyIcon))
                : DecoratedBox(
                    decoration: BoxDecoration(
                      color: (iconColor ?? AppColors.secondary500).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 28, color: iconColor),
                  ),
          ),

          const AppSpacer.sm(horizontal: true),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  title,
                  variant: AppTextVariant.bodySmall,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                const AppSpacer.xs(),
                AppText(
                  subtitle,
                  variant: AppTextVariant.labelSmall,
                  fontWeight: FontWeight.w500,
                  color: Colors.black54,
                  maxLines: 2,
                ),
              ],
            ),
          ),

          if (actionLabel != null) ...[
            const AppSpacer.sm(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                // Langsung ke panduan foto KTP (akun personal).
                await context.push(AppRoutes.idCardGuide);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary500,
                  borderRadius: BorderRadius.circular(
                    AppRadius.full,
                  ),
                ),
                child: AppText(
                  actionLabel!,
                  variant: AppTextVariant.labelSmall,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
