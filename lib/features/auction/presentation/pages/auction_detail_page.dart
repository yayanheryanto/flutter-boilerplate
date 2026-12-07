import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/utils/currency_formatter.dart';
import 'package:emas/features/auction/domain/entities/auction_detail.dart';
import 'package:emas/features/auction/presentation/bloc/auction_detail/auction_detail_cubit.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Detail lelang (`GET /auctions/{auction_id}`): gambar, nama & tahun, harga
/// dasar, grade, Info Lelang, Estimasi Biaya Admin, Detail Barang, tombol
/// Beli NPL.
class AuctionDetailPage extends StatelessWidget {
  final String auctionId;

  const AuctionDetailPage({super.key, required this.auctionId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<AuctionDetailCubit>();
        unawaited(cubit.load(auctionId));
        return cubit;
      },
      child: AppScaffoldWrapper(
        backgroundColor: AppColors.white,
        appBar: const AppPageBar(title: 'Live Auction'),
        body: BlocBuilder<AuctionDetailCubit, AuctionDetailState>(
          builder: (context, state) => switch (state) {
            AuctionDetailLoading() => const _DetailSkeleton(),
            AuctionDetailFailure(:final message) => ErrorStateWidget(
                message: message,
                onRetry: () => unawaited(context.read<AuctionDetailCubit>().load(auctionId)),
              ),
            AuctionDetailLoaded(:final detail) => _DetailContent(detail: detail),
          },
        ),
      ),
    );
  }
}

// ─── Konten ───────────────────────────────────────────────────────────────────

class _DetailContent extends StatelessWidget {
  final AuctionDetail detail;

  const _DetailContent({required this.detail});

  static final _scheduleFormat = DateFormat('d MMMM yyyy, HH.mm', 'id_ID');

  @override
  Widget build(BuildContext context) {
    final ppnNote = detail.ppnPercent > 0 ? '*Terdapat biaya PPN ${detail.ppnPercent}%' : null;
    final at = detail.auctionAt;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacings.lg),
            children: [
              // Foto unit (skeleton saat memuat; abu-abu bila tidak ada).
              detail.imageUrl == null
                  ? Container(height: _imageHeight, color: AppColors.neutral200)
                  : AppImage(src: detail.imageUrl, width: double.infinity, height: _imageHeight),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.md, AppSpacings.md, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(detail.name, variant: AppTextVariant.titleMedium, fontWeight: FontWeight.w700),
                    if (detail.year.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      AppText('Tahun ${detail.year}', variant: AppTextVariant.bodySmall, fontWeight: FontWeight.w600),
                    ],
                    const AppSpacer.md(),
                    const AppText('Harga Dasar', variant: AppTextVariant.bodySmall, fontWeight: FontWeight.w600),
                    const SizedBox(height: 2),
                    _PriceWithNote(price: detail.basePrice, note: ppnNote),
                    if (detail.grades.isNotEmpty) ...[
                      const AppSpacer.md(),
                      const AppText('Grade', variant: AppTextVariant.bodyMedium, fontWeight: FontWeight.w700),
                      const AppSpacer.sm(),
                      _GradeRow(grades: detail.grades),
                    ],
                    const AppSpacer.md(),
                    _InfoCard(
                      title: 'Info Lelang',
                      rows: [
                        if (at != null) ('Jadwal Lelang', '${_scheduleFormat.format(at)} WIB'),
                        ('Lokasi Lelang', detail.location),
                        ('Blok Unit', detail.unitBlock),
                        ('Nomor PIC', '${detail.picName} ${detail.picPhone}'.trim()),
                      ],
                    ),
                    const AppSpacer.md(),
                    _CardBox(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppText('Estimasi Biaya Admin', variant: AppTextVariant.bodyMedium, fontWeight: FontWeight.w700),
                          const AppSpacer.xs(),
                          _PriceWithNote(price: detail.adminFee, note: ppnNote),
                        ],
                      ),
                    ),
                    if (detail.specs.isNotEmpty) ...[
                      const AppSpacer.md(),
                      _InfoCard(
                        title: 'Detail Barang',
                        rows: [for (final s in detail.specs) (s.label, s.value)],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        _BottomBar(
          // TODO: alur Beli NPL untuk lelang ini.
          onBuyNpl: () {},
        ),
      ],
    );
  }
}

const double _imageHeight = 200;

/// Harga tebal + catatan kecil (PPN) di sampingnya.
class _PriceWithNote extends StatelessWidget {
  final int price;
  final String? note;

  const _PriceWithNote({required this.price, this.note});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: AppSpacings.xs,
      children: [
        AppText(CurrencyFormatter.rupiah(price), variant: AppTextVariant.titleMedium, fontWeight: FontWeight.w700),
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: AppText(note!, fontSize: 10, color: AppColors.textSecondary),
          ),
      ],
    );
  }
}

class _GradeRow extends StatelessWidget {
  final List<AuctionGrade> grades;

  const _GradeRow({required this.grades});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [for (final g in grades) _GradeItem(grade: g)],
    );
  }
}

/// Label di atas, huruf grade di kotak kuning muda berbingkai kuning.
class _GradeItem extends StatelessWidget {
  final AuctionGrade grade;

  const _GradeItem({required this.grade});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppText(grade.name, fontSize: 10, color: AppColors.textPrimary),
        const SizedBox(height: 4),
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF9E6),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.primary500),
          ),
          child: AppText(grade.grade, variant: AppTextVariant.titleMedium, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

/// Kartu putih berbingkai abu tipis.
class _CardBox extends StatelessWidget {
  final Widget child;

  const _CardBox({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacings.sm + 4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: child,
    );
  }
}

/// Kartu berjudul berisi baris "label : nilai".
class _InfoCard extends StatelessWidget {
  final String title;
  final List<(String, String)> rows;

  const _InfoCard({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return _CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(title, variant: AppTextVariant.bodyMedium, fontWeight: FontWeight.w700),
          const AppSpacer.sm(),
          for (final (label, value) in rows) _InfoRow(label: label, value: value),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: AppText(label, variant: AppTextVariant.bodySmall)),
          Expanded(
            flex: 3,
            child: AppText(
              ': ${value.isEmpty ? '-' : value}',
              variant: AppTextVariant.bodySmall,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final VoidCallback onBuyNpl;

  const _BottomBar({required this.onBuyNpl});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.neutral200)),
      ),
      padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.sm, AppSpacings.md, AppSpacings.md),
      child: SafeArea(
        top: false,
        child: AppButton(label: 'Beli NPL', borderRadius: AppRadius.full, onPressed: onBuyNpl),
      ),
    );
  }
}

// ─── Skeleton ─────────────────────────────────────────────────────────────────

/// Urutan & jarak sama dengan [_DetailContent].
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget card(int rows) => _CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonLines(widthFactors: [0.35]),
              const AppSpacer.sm(),
              for (var i = 0; i < rows; i++) const SkeletonLines(widthFactors: [0.85], fontSize: 12, lineHeight: 1.7),
            ],
          ),
        );

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(width: double.infinity, height: _imageHeight, borderRadius: 0),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.md, AppSpacings.md, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonLines(widthFactors: [0.7], fontSize: 16),
                const SkeletonLines(widthFactors: [0.2], fontSize: 12),
                const AppSpacer.md(),
                const SkeletonLines(widthFactors: [0.22], fontSize: 12),
                const SkeletonLines(widthFactors: [0.45], fontSize: 16),
                const AppSpacer.md(),
                const SkeletonLines(widthFactors: [0.15]),
                const AppSpacer.sm(),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SkeletonBox(width: 40, height: 54, borderRadius: AppRadius.md),
                    SkeletonBox(width: 40, height: 54, borderRadius: AppRadius.md),
                    SkeletonBox(width: 40, height: 54, borderRadius: AppRadius.md),
                    SkeletonBox(width: 40, height: 54, borderRadius: AppRadius.md),
                  ],
                ),
                const AppSpacer.md(),
                card(4),
                const AppSpacer.md(),
                card(1),
                const AppSpacer.md(),
                card(7),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
