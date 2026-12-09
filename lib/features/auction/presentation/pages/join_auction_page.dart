import 'dart:async';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/auction/presentation/bloc/join_auction/join_auction_cubit.dart';
import 'package:emas/features/auction/presentation/widgets/participation_badge.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/features/auction/domain/entities/auction_item.dart';
import 'package:emas/features/auction/domain/entities/auction_list_item.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/buttons/app_button.dart';
import 'package:emas/shared/widgets/display/app_display.dart';
import 'package:emas/shared/widgets/skeleton/skeleton_atoms.dart';
import 'package:emas/shared/widgets/skeleton/skeleton_molecules.dart';
import 'package:emas/shared/widgets/typography/app_text.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// ─── Icons & warna per kategori ───────────────────────────────────────────────

const _categoryIcons = {
  AuctionCategory.mobil: Icons.directions_car_rounded,
  AuctionCategory.motor: Icons.two_wheeler_rounded,
  AuctionCategory.elektronik: Icons.laptop_rounded,
};

const _categoryIconColors = {
  AuctionCategory.mobil: Color(0xFFF5C842),
  AuctionCategory.motor: Color(0xFFE8834A),
  AuctionCategory.elektronik: Color(0xFF7B9FD4),
};

const _auctionCategories = [
  AuctionCategory.mobil,
  AuctionCategory.motor,
  AuctionCategory.elektronik,
];

/// `product_id` → kategori, untuk ikon & label kartu.
AuctionCategory _categoryOf(AuctionListItem auction) =>
    JoinAuctionCubit.productIds.entries
        .where((e) => e.value == auction.productId)
        .map((e) => e.key)
        .firstOrNull ??
    AuctionCategory.lainnya;

// ─── Page ─────────────────────────────────────────────────────────────────────

/// Tab Ikut Lelang: pilih objek lelang, lalu lelangnya dari
/// `GET /auctions?product_id=` (sama dengan daftar dari dashboard) dibagi Sedang Berlangsung / Akan Datang.
class JoinAuctionPage extends StatelessWidget {
  const JoinAuctionPage({super.key});

  /// "Lihat Semua" → daftar lelang kategori ini dengan status [status].
  static void _seeAll(BuildContext context, JoinAuctionState state, String status) {
    final productId = JoinAuctionCubit.productIds[state.selectedCategory];
    unawaited(context.push(AppRoutes.auctionListPath(productId: productId, status: status)));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<JoinAuctionCubit>();
        unawaited(cubit.load());
        return cubit;
      },
      child: BlocBuilder<JoinAuctionCubit, JoinAuctionState>(
        builder: (context, state) {
          final cubit = context.read<JoinAuctionCubit>();
          return AppScaffoldWrapper(
            backgroundColor: AppColors.neutral50,
            appBar: const AppPageBar(
              title: 'Ikut Lelang',
              showBackButton: false,
              titleSpacing: AppSpacings.md,
              titleVariant: AppPageBarTitleVariant.withIcon,
              titleIcon: Icons.gavel_rounded,
            ),
            body: RefreshIndicator(
              onRefresh: cubit.refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                children: [
                  // ── Objek Lelang ──────────────────────────────────────
                  _SectionContainer(
                    padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.md, AppSpacings.md, AppSpacings.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppText('Objek Lelang', variant: AppTextVariant.titleSmall, fontWeight: FontWeight.w600),
                        const AppSpacer.md(),
                        _CategorySelector(
                          selected: state.selectedCategory,
                          onSelected: (category) async {
                            // Elektronik belum punya jadwal lelang (sama seperti di dashboard).
                            if (!JoinAuctionCubit.productIds.containsKey(category)) {
                              await context.push(AppRoutes.featureUnavailablePath(title: category.label));
                              return;
                            }
                            await cubit.selectCategory(category);
                          },
                        ),
                      ],
                    ),
                  ),
                  const AppSpacer.sm(),
                  if (state.status == JoinAuctionStatus.failure)
                    _SectionContainer(
                      padding: const EdgeInsets.all(AppSpacings.lg),
                      child: _ErrorView(message: state.errorMessage, onRetry: cubit.load),
                    )
                  else ...[
                    _AuctionSection(
                      title: 'Sedang Berlangsung',
                      loading: state.status == JoinAuctionStatus.loading,
                      auctions: state.live,
                      emptyText: 'Belum ada lelang yang sedang berlangsung.',
                      onSeeAll: state.liveHasMore ? () => _seeAll(context, state, 'live') : null,
                    ),
                    const AppSpacer.sm(),
                    _AuctionSection(
                      title: 'Akan Datang',
                      loading: state.status == JoinAuctionStatus.loading,
                      auctions: state.upcoming,
                      emptyText: 'Belum ada jadwal lelang berikutnya.',
                      onSeeAll: state.upcomingHasMore ? () => _seeAll(context, state, 'upcoming') : null,
                    ),
                  ],
                  const AppSpacer.lg(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Section lelang───────────────────────────────────────────────────────────

class _AuctionSection extends StatelessWidget {
  final String title;
  final bool loading;
  final List<AuctionListItem> auctions;
  final String emptyText;

  /// "Lihat Semua" di kanan judul; `null` = disembunyikan (tidak ada data lain).
  final VoidCallback? onSeeAll;

  const _AuctionSection({
    required this.title,
    required this.loading,
    required this.auctions,
    required this.emptyText,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionContainer(
      padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.md, AppSpacings.md, AppSpacings.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: AppText(title, variant: AppTextVariant.titleSmall, fontWeight: FontWeight.w600)),
              if (onSeeAll != null && !loading)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onSeeAll,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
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
          const AppSpacer.md(),
          if (loading)
            for (var i = 0; i < 2; i++)
              const Padding(padding: EdgeInsets.only(bottom: AppSpacings.sm), child: _AuctionCardSkeleton())
          else if (auctions.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacings.md),
              child: AppText(emptyText, variant: AppTextVariant.labelMedium, color: AppColors.textSecondary),
            )
          else
            for (final auction in auctions)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacings.sm),
                child: _AuctionListCard(auction: auction),
              ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String? message;
  final Future<void> Function() onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppText(
          message ?? 'Gagal memuat jadwal lelang',
          variant: AppTextVariant.bodyMedium,
          textAlign: TextAlign.center,
          color: AppColors.textSecondary,
        ),
        const AppSpacer.md(),
        AppButton(label: 'Coba Lagi', variant: AppButtonVariant.outlined, onPressed: () async => onRetry()),
      ],
    );
  }
}

// ─── Category Selector ────────────────────────────────────────────────────────

class _CategorySelector extends StatelessWidget {
  final AuctionCategory selected;
  final ValueChanged<AuctionCategory> onSelected;

  const _CategorySelector({
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _auctionCategories
          .map(
            (cat) => Padding(
              padding: const EdgeInsets.only(right: AppSpacings.sm),
              child: _CategoryChip(
                category: cat,
                isSelected: cat == selected,
                onTap: () => onSelected(cat),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final AuctionCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final icon = _categoryIcons[category] ?? Icons.category_rounded;
    final iconColor = _categoryIconColors[category] ?? AppColors.primary500;
    // final bgColor = _categoryIconBg[category] ?? AppColors.neutral100;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 88,
        padding: const EdgeInsets.symmetric(vertical: AppSpacings.sm),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary500.withValues(alpha: 0.08) : AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? AppColors.primary500 : AppColors.neutral200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 44,
              decoration: BoxDecoration(
                // color: bgColor,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Center(
                child: Icon(icon, color: iconColor, size: 30),
              ),
            ),
            const SizedBox(height: 6),
            AppText(
              category.label,
              variant: AppTextVariant.labelSmall,
              fontWeight: FontWeight.w500,
              color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Kartu lelang─────────────────────────────────────────────────────────────

class _AuctionListCard extends StatelessWidget {
  final AuctionListItem auction;

  const _AuctionListCard({required this.auction});

  static final _date = DateFormat('d MMM yyyy', 'id_ID');
  static final _time = DateFormat('HH.mm', 'id_ID');

  /// Buka detail / room, lalu muat ulang daftar saat kembali (status &
  /// tawaran user terbaru).
  static Future<void> _open(BuildContext context, String location) async {
    final cubit = context.read<JoinAuctionCubit>();
    await context.push(location);
    await cubit.refresh();
  }

  /// "8 Des 2026  |  10.00 - 13.00".
  static String _schedule(AuctionListItem a) {
    final start = a.startAt;
    if (start == null) return '';
    final end = a.endAt;
    return '${_date.format(start)}  |  ${_time.format(start)}${end == null ? '' : ' - ${_time.format(end)}'}';
  }

  @override
  Widget build(BuildContext context) {
    final category = _categoryOf(auction);
    final icon = _categoryIcons[category] ?? Icons.category_rounded;
    final iconColor = _categoryIconColors[category] ?? AppColors.primary500;
    final isLive = auction.isLive;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Area info → detail lelang; tombol Ikut Lelang di bawah terpisah.
          Material(
            color: AppColors.white,
            child: InkWell(
              onTap: () => _open(context, AppRoutes.auctionDetailPath(auction.id)),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacings.md),
                child: Row(
                  children: [
                    // Foto lelang (skeleton saat dimuat); tanpa foto / gagal → ikon kategori.
                    AppImage(
                      src: auction.imageUrl,
                      width: 56,
                      height: 56,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      errorWidget: Center(child: Icon(icon, color: iconColor, size: 38)),
                    ),
                    const SizedBox(width: AppSpacings.md),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            category.label,
                            variant: AppTextVariant.labelMedium,
                            color: AppColors.textPrimary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          AppText(
                            'Mega Finance ${auction.branchName}',
                            variant: AppTextVariant.labelMedium,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          AppText(
                            _schedule(auction),
                            variant: AppTextVariant.labelMedium,
                            color: AppColors.textPrimary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (auction.participation.hasBid) ...[
                            const SizedBox(height: 6),
                            ParticipationBadge(participation: auction.participation),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Ikut Lelang (→ Live Auction): aktif hanya untuk lelang yang sedang berlangsung.
          Material(
            color: isLive ? AppColors.primary500 : AppColors.neutral200,
            child: InkWell(
              onTap: isLive ? () => _open(context, AppRoutes.liveAuctionPath(auction.id)) : null,
              child: SizedBox(
                width: double.infinity,
                height: 34,
                child: Center(
                  child: AppText(
                    isLive ? joinAuctionLabel(auction.participation) : 'Belum Dimulai',
                    variant: AppTextVariant.labelMedium,
                    fontWeight: FontWeight.w600,
                    color: isLive ? AppColors.textPrimary : AppColors.textSecondary,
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

/// Skeleton seukuran [_AuctionListCard].
class _AuctionCardSkeleton extends StatelessWidget {
  const _AuctionCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: const Column(
        children: [
          Padding(
            padding: EdgeInsets.all(AppSpacings.md),
            child: Row(
              children: [
                SkeletonBox(width: 56, height: 56, borderRadius: AppRadius.md),
                SizedBox(width: AppSpacings.md),
                Expanded(child: SkeletonLines(widthFactors: [0.3, 0.75, 0.6], fontSize: 12)),
              ],
            ),
          ),
          SkeletonBox(width: double.infinity, height: 34, borderRadius: 0),
        ],
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

class _SectionContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _SectionContainer({
    required this.child,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.white,
      padding: padding,
      child: child,
    );
  }
}
