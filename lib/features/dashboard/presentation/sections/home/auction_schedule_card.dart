import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/features/auction/domain/entities/auction_list_item.dart';
import 'package:emas/features/auction/domain/usecases/get_auction_schedule_usecase.dart';
import 'package:emas/features/auction/presentation/widgets/participation_badge.dart';
import 'package:emas/features/dashboard/presentation/bloc/auction_schedule/auction_schedule_cubit.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/display/app_display.dart';
import 'package:emas/shared/widgets/skeleton/skeleton_atoms.dart';
import 'package:emas/shared/widgets/skeleton/skeleton_molecules.dart';
import 'package:emas/shared/widgets/typography/app_text.dart';

const double _cardHeight = 110;

/// Bagian "Jadwal Lelang" di Beranda: 5 lelang terdekat dari semua kategori
/// (`GET /auctions?product_id=all&page=1&per_page=5`). "Lihat Semua" →
/// `/auction-list?product_id=all`.
///
/// Butuh [AuctionScheduleCubit] di atasnya (disediakan `DashboardPage`).
class AuctionScheduleSection extends StatelessWidget {
  const AuctionScheduleSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Header(),
        const AppSpacer.sm(),
        SizedBox(
          height: _cardHeight,
          child: BlocBuilder<AuctionScheduleCubit, AuctionScheduleState>(
            builder: (context, state) => switch (state.status) {
              AuctionScheduleStatus.loading => _HorizontalList(
                  itemCount: 3,
                  itemBuilder: (_, _) => const _AuctionScheduleCardSkeleton(),
                ),
              AuctionScheduleStatus.failure => _Message(
                  text: state.errorMessage ?? 'Gagal memuat jadwal lelang',
                  onRetry: () => unawaited(context.read<AuctionScheduleCubit>().load()),
                ),
              AuctionScheduleStatus.loaded when state.auctions.isEmpty =>
                const _Message(text: 'Belum ada lelang saat ini'),
              AuctionScheduleStatus.loaded => _HorizontalList(
                  itemCount: state.auctions.length,
                  itemBuilder: (_, index) => AuctionScheduleCard(auction: state.auctions[index]),
                ),
            },
          ),
        ),
        const AppSpacer.lg(),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacings.md),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primary500.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(Icons.calendar_month_rounded, size: 18, color: AppColors.primary500),
          ),
          const AppSpacer.sm(horizontal: true),
          const AppText('Jadwal Lelang', variant: AppTextVariant.titleSmall, fontWeight: FontWeight.bold),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => unawaited(
              context.push(AppRoutes.auctionListPath(productId: GetAuctionScheduleUseCase.allProducts)),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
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
    );
  }
}

class _HorizontalList extends StatelessWidget {
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  const _HorizontalList({required this.itemCount, required this.itemBuilder});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacings.md),
      itemCount: itemCount,
      itemBuilder: itemBuilder,
    );
  }
}

class _Message extends StatelessWidget {
  final String text;
  final VoidCallback? onRetry;

  const _Message({required this.text, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacings.md),
      child: Container(
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.neutral50,
          borderRadius: BorderRadius.circular(AppSpacings.md),
          border: Border.all(color: AppColors.neutral200),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(text, variant: AppTextVariant.labelMedium, color: AppColors.textSecondary),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: const AppText('Coba lagi', variant: AppTextVariant.labelMedium, color: AppColors.info500),
              ),
          ],
        ),
      ),
    );
  }
}

BoxDecoration _cardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppSpacings.md),
      border: Border.all(color: Colors.black.withValues(alpha: 0.3), width: 0.5),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(1, 1)),
      ],
    );

/// Kartu satu lelang: tap → detail lelang; tombol bawah "Ikut Lelang"
/// (berlangsung → Live Auction) atau "Belum Dimulai" (akan datang).
class AuctionScheduleCard extends StatelessWidget {
  final AuctionListItem auction;

  const AuctionScheduleCard({super.key, required this.auction});

  /// Buka detail / room, lalu muat ulang jadwal saat kembali (status & tawaran user).
  static Future<void> _open(BuildContext context, String location) async {
    final cubit = context.read<AuctionScheduleCubit>();
    await context.push(location);
    await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final isLive = auction.isLive;
    return Container(
      width: MediaQuery.sizeOf(context).width * 0.65,
      height: _cardHeight,
      margin: const EdgeInsets.only(right: 8),
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration(),
      child: Column(
        children: [
          SizedBox(
            height: 80,
            child: Material(
              color: Colors.white,
              child: InkWell(
                onTap: () => unawaited(_open(context, AppRoutes.auctionDetailPath(auction.id))),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                  child: Row(
                    children: [
                      Stack(
                        children: [
                          AppImage(
                            src: auction.imageUrl,
                            width: 56,
                            height: 56,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          // Tawaran user: titik hijau (tertinggi) / merah (disalip).
                          if (auction.participation.hasBid)
                            Positioned(
                              top: 3,
                              right: 3,
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: auction.participation.isTopBidder ? AppColors.success500 : AppColors.error500,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.white, width: 2),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              auction.name,
                              variant: AppTextVariant.labelMedium,
                              fontWeight: FontWeight.w600,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(height: 1),
                            AppText(
                              'Mega Finance ${auction.branchName}',
                              variant: AppTextVariant.labelSmall,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            AppText(
                              auction.time.isEmpty ? auction.date : '${auction.date} | ${auction.time}',
                              variant: AppTextVariant.labelSmall,
                              color: AppColors.textPrimary,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Material(
              color: isLive ? AppColors.primary500 : AppColors.neutral200,
              child: InkWell(
                onTap: isLive ? () => unawaited(_open(context, AppRoutes.liveAuctionPath(auction.id))) : null,
                child: Center(
                  child: AppText(
                    isLive ? joinAuctionLabel(auction.participation) : 'Belum Dimulai',
                    variant: AppTextVariant.labelSmall,
                    fontWeight: FontWeight.w600,
                    color: isLive ? Colors.black : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuctionScheduleCardSkeleton extends StatelessWidget {
  const _AuctionScheduleCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width * 0.65,
      height: _cardHeight,
      margin: const EdgeInsets.only(right: 8),
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration(),
      child: const Column(
        children: [
          SizedBox(
            height: 80,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              child: Row(
                children: [
                  SkeletonBox(width: 56, height: 56, borderRadius: AppRadius.md),
                  SizedBox(width: 8),
                  Expanded(child: SkeletonLines(widthFactors: [0.8, 0.6, 0.5], fontSize: 11)),
                ],
              ),
            ),
          ),
          Expanded(child: SkeletonBox(width: double.infinity, height: double.infinity, borderRadius: 0)),
        ],
      ),
    );
  }
}
