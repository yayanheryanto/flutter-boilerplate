import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/promo/domain/entities/promo.dart';
import 'package:emas/features/promo/presentation/bloc/promo_detail/promo_detail_cubit.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Detail promo: gambar, judul, masa berlaku, dan deskripsi.
class PromoDetailPage extends StatelessWidget {
  final String promoId;

  const PromoDetailPage({super.key, required this.promoId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<PromoDetailCubit>();
        unawaited(cubit.load(promoId));
        return cubit;
      },
      child: AppScaffoldWrapper(
        backgroundColor: AppColors.white,
        appBar: const AppPageBar(title: 'Detail Promo'),
        body: BlocBuilder<PromoDetailCubit, PromoDetailState>(
          builder: (context, state) {
            return switch (state) {
              PromoDetailLoading() => const _PromoDetailSkeleton(),
              PromoDetailFailure(:final message) => ErrorStateWidget(
                  message: message,
                  onRetry: () => unawaited(context.read<PromoDetailCubit>().load(promoId)),
                ),
              PromoDetailLoaded(:final promo) => _PromoDetailContent(promo: promo),
            };
          },
        ),
      ),
    );
  }
}

class _PromoDetailContent extends StatelessWidget {
  final Promo promo;

  const _PromoDetailContent({required this.promo});

  @override
  Widget build(BuildContext context) {
    final validUntil = promo.validUntil;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacings.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tag Hero sama dengan carousel → transisi gambar mulus.
          Hero(
            tag: 'promo-image-${promo.id}',
            child: Container(
              width: double.infinity,
              color: Colors.grey.shade200,
              child: AppImage(
                src: promo.imageUrl,
                width: double.infinity,
                height: 28.h,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacings.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  promo.title,
                  variant: AppTextVariant.headlineSmall,
                  fontWeight: FontWeight.w700,
                ),
                if (promo.subtitle.isNotEmpty) ...[
                  const AppSpacer.xs(),
                  AppText(
                    promo.subtitle,
                    color: AppColors.neutral600,
                  ),
                ],
                if (validUntil != null) ...[
                  const AppSpacer.md(),
                  _ValidityBadge(validUntil: validUntil),
                ],
                const AppSpacer.lg(),
                const AppText(
                  'Deskripsi',
                  variant: AppTextVariant.titleSmall,
                  fontWeight: FontWeight.w700,
                ),
                const AppSpacer.sm(),
                AppText(
                  promo.description,
                  color: AppColors.neutral700,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ValidityBadge extends StatelessWidget {
  final DateTime validUntil;

  const _ValidityBadge({required this.validUntil});

  @override
  Widget build(BuildContext context) {
    final label = DateFormat('d MMMM yyyy', 'id_ID').format(validUntil);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacings.sm, vertical: AppSpacings.xs),
      decoration: BoxDecoration(
        color: AppColors.primary500.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.schedule_rounded, size: 16, color: AppColors.primary500),
          const AppSpacer.xs(horizontal: true),
          AppText(
            'Berlaku hingga $label',
            variant: AppTextVariant.bodySmall,
            fontWeight: FontWeight.w600,
            color: AppColors.primary500,
          ),
        ],
      ),
    );
  }
}

class _PromoDetailSkeleton extends StatelessWidget {
  const _PromoDetailSkeleton();

  @override
  Widget build(BuildContext context) {
    // Urutan & jarak sama dengan _PromoDetailContent.
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: double.infinity, height: 28.h, borderRadius: 0),
          const Padding(
            padding: EdgeInsets.all(AppSpacings.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Judul (headlineSmall, 2 baris).
                SkeletonLines(widthFactors: [0.95, 0.55], fontSize: 24),
                AppSpacer.xs(),
                // Subjudul.
                SkeletonLines(widthFactors: [0.75]),
                AppSpacer.md(),
                // Badge "Berlaku hingga …".
                SkeletonBox(width: 210, height: 28, borderRadius: AppRadius.md),
                AppSpacer.lg(),
                // Label "Deskripsi" (titleSmall).
                SkeletonLines(widthFactors: [0.25]),
                AppSpacer.sm(),
                // Isi deskripsi.
                SkeletonLines(widthFactors: [1, 1, 1, 0.8, 1, 1, 0.55]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
