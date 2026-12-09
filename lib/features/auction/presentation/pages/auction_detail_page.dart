import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/utils/currency_formatter.dart';
import 'package:emas/features/auction/domain/entities/auction_detail.dart';
import 'package:emas/features/auction/presentation/bloc/auction_detail/auction_detail_cubit.dart';
import 'package:emas/features/auction/presentation/widgets/participation_badge.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Detail lelang (`GET /auctions/{auction_id}`): foto (geser), kondisi, nama
/// & tahun, harga dasar, grade, Info Lelang, Estimasi Biaya Admin, Detail
/// Barang + Dokumen, Deskripsi Barang, Keterangan Tambahan, tombol Ikut Lelang.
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
        appBar: const AppPageBar(title: 'Ikut Lelangg'),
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

  static final _dateFormat = DateFormat('d MMMM yyyy', 'id_ID');
  static final _timeFormat = DateFormat('HH.mm', 'id_ID');

  /// "12 Desember 2026, 10.00 - 13.00 WIB" (jam selesai bila ada).
  String? get _schedule {
    final start = detail.auctionStart;
    if (start == null) return null;
    final end = detail.auctionEnd;
    final time = end == null ? _timeFormat.format(start) : '${_timeFormat.format(start)} - ${_timeFormat.format(end)}';
    return '${_dateFormat.format(start)}, $time WIB';
  }

  String get _branch => [detail.branchCode, detail.branchName].where((e) => e.isNotEmpty).join(' - ');

  @override
  Widget build(BuildContext context) {
    final ppnNote = detail.ppnPercent > 0 ? '*Terdapat biaya PPN ${detail.ppnPercent}%' : null;
    final schedule = _schedule;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacings.lg),
            children: [
              _ImageCarousel(imageUrls: detail.imageUrls, conditionPercent: detail.conditionPercent),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.sm, AppSpacings.md, 0),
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
                      const AppText('Grade', fontWeight: FontWeight.w700),
                      const AppSpacer.sm(),
                      _GradeRow(grades: detail.grades),
                    ],
                    const AppSpacer.md(),
                    _InfoCard(
                      title: 'Info Lelang',
                      rows: [
                        if (schedule != null) ('Jadwal Lelang', schedule),
                        ('Lokasi Lelang', detail.location),
                        if (_branch.isNotEmpty) ('Cabang MF', _branch),
                        ('Blok Unit', detail.unitBlock),
                        ('Nomor PIC', '${detail.picName} ${detail.picPhone}'.trim()),
                      ],
                    ),
                    const AppSpacer.md(),
                    _CardBox(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppText('Estimasi Biaya Admin', fontWeight: FontWeight.w700),
                          const AppSpacer.xs(),
                          _PriceWithNote(price: detail.adminFee, note: ppnNote),
                        ],
                      ),
                    ),
                    if (detail.specs.isNotEmpty || detail.documents.isNotEmpty) ...[
                      const AppSpacer.md(),
                      _InfoCard(
                        title: 'Detail Barang',
                        rows: [for (final s in detail.specs) (s.label, s.value)],
                        subTitle: detail.documents.isEmpty ? null : 'Dokumen',
                        subRows: [
                          for (final d in detail.documents) (d.name, d.available ? 'Ada' : 'Tidak Ada'),
                        ],
                      ),
                    ],
                    if (detail.description.isNotEmpty) ...[
                      const AppSpacer.md(),
                      _TextCard(title: 'Deskripsi Barang', lines: [detail.description]),
                    ],
                    if (detail.notes.isNotEmpty) ...[
                      const AppSpacer.md(),
                      _TextCard(title: 'Keterangan Tambahan', lines: detail.notes, bullet: true),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        _BottomBar(
          status: detail.status,
          participation: detail.participation,
          onJoin: () async {
            final cubit = context.read<AuctionDetailCubit>();
            await context.push(AppRoutes.liveAuctionPath(detail.id));
            // Kembali dari room → status & tawaran user terbaru.
            await cubit.refresh(detail.id);
          },
        ),
      ],
    );
  }
}

const double _imageHeight = 200;

/// Carousel foto unit: geser otomatis tiap 4 detik (berhenti saat disentuh),
/// bisa digeser manual atau lewat panah kiri/kanan (berputar di ujung), titik
/// penanda di bawah foto. Di bawahnya baris "Kondisi 85%" dan penanda "3/12".
class _ImageCarousel extends StatefulWidget {
  final List<String> imageUrls;
  final int? conditionPercent;

  const _ImageCarousel({required this.imageUrls, this.conditionPercent});

  @override
  State<_ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<_ImageCarousel> {
  static const _autoSlideInterval = Duration(seconds: 4);
  static const _slideDuration = Duration(milliseconds: 400);

  final _controller = PageController();
  Timer? _timer;
  int _index = 0;

  int get _count => widget.imageUrls.length;

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startAutoSlide() {
    _timer?.cancel();
    if (_count < 2) return;
    _timer = Timer.periodic(_autoSlideInterval, (_) => _go(1));
  }

  /// Pindah [delta] foto; berputar ke awal/akhir di ujung.
  void _go(int delta) {
    if (!_controller.hasClients || _count < 2) return;
    final target = (_index + delta) % _count;
    unawaited(_controller.animateToPage(target < 0 ? target + _count : target, duration: _slideDuration, curve: Curves.easeInOut));
  }

  /// Interaksi manual → ulangi hitungan auto-slide dari awal.
  void _onUserNavigate(int delta) {
    _go(delta);
    _startAutoSlide();
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.imageUrls;
    final condition = widget.conditionPercent;

    return Column(
      children: [
        SizedBox(
          height: _imageHeight,
          child: urls.isEmpty
              ? const ColoredBox(color: AppColors.neutral200, child: SizedBox.expand())
              : Listener(
                  // Jeda auto-slide selama jari menyentuh carousel.
                  onPointerDown: (_) => _timer?.cancel(),
                  onPointerUp: (_) => _startAutoSlide(),
                  onPointerCancel: (_) => _startAutoSlide(),
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: _controller,
                        itemCount: urls.length,
                        onPageChanged: (i) => setState(() => _index = i),
                        itemBuilder: (_, i) => AppImage(src: urls[i], width: double.infinity, height: _imageHeight),
                      ),
                      if (urls.length > 1) ...[
                        Positioned(
                          left: AppSpacings.sm,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: _ArrowButton(icon: Icons.chevron_left_rounded, onTap: () => _onUserNavigate(-1)),
                          ),
                        ),
                        Positioned(
                          right: AppSpacings.sm,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: _ArrowButton(icon: Icons.chevron_right_rounded, onTap: () => _onUserNavigate(1)),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: AppSpacings.sm,
                          child: _Dots(count: urls.length, index: _index),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
        if (condition != null || urls.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.sm, AppSpacings.md, 0),
            child: Row(
              children: [
                if (condition != null)
                  Text(
                    'Kondisi $condition%',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.italic,
                          color: AppColors.textPrimary,
                        ),
                  ),
                const Spacer(),
                if (urls.length > 1)
                  AppText('${_index + 1}/${urls.length}', variant: AppTextVariant.bodySmall, color: AppColors.textSecondary),
              ],
            ),
          ),
      ],
    );
  }
}

/// Titik penanda foto aktif (lebar) di atas foto.
class _Dots extends StatelessWidget {
  final int count;
  final int index;

  const _Dots({required this.count, required this.index});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            width: i == index ? 16 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == index ? AppColors.white : AppColors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
      ],
    );
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ArrowButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, color: AppColors.white, size: 22),
        ),
      ),
    );
  }
}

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

  /// Sub-bagian opsional di kartu yang sama (mis. "Dokumen").
  final String? subTitle;
  final List<(String, String)> subRows;

  const _InfoCard({required this.title, required this.rows, this.subTitle, this.subRows = const []});

  @override
  Widget build(BuildContext context) {
    return _CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(title, fontWeight: FontWeight.w700),
          const AppSpacer.sm(),
          for (final (label, value) in rows) _InfoRow(label: label, value: value),
          if (subTitle != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacings.sm),
              child: Divider(height: 1, color: AppColors.neutral200),
            ),
            AppText(subTitle!, variant: AppTextVariant.bodySmall, fontWeight: FontWeight.w700),
            const AppSpacer.xs(),
            for (final (label, value) in subRows) _InfoRow(label: label, value: value),
          ],
        ],
      ),
    );
  }
}

/// Kartu berjudul berisi paragraf, atau poin-poin bila [bullet].
class _TextCard extends StatelessWidget {
  final String title;
  final List<String> lines;
  final bool bullet;

  const _TextCard({required this.title, required this.lines, this.bullet = false});

  @override
  Widget build(BuildContext context) {
    return _CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(title, fontWeight: FontWeight.w700),
          const AppSpacer.sm(),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: bullet
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppText('•  ', variant: AppTextVariant.bodySmall),
                        Expanded(child: AppText(line, variant: AppTextVariant.bodySmall, height: 1.4)),
                      ],
                    )
                  : AppText(line, variant: AppTextVariant.bodySmall, height: 1.4),
            ),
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
  final AuctionStatus status;
  final AuctionParticipation participation;
  final VoidCallback onJoin;

  const _BottomBar({required this.status, required this.participation, required this.onJoin});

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Tawaran user (tertinggi / disalip) di atas tombol.
            if (participation.hasBid) ...[
              ParticipationBadge(participation: participation, showAmount: true),
              const SizedBox(height: AppSpacings.sm),
            ],
            AppButton(
              // Hanya bisa masuk room saat lelang berlangsung.
              label: switch (status) {
                AuctionStatus.live => joinAuctionLabel(participation),
                AuctionStatus.upcoming => 'Belum Dimulai',
                AuctionStatus.ended => 'Lelang Selesai',
              },
              borderRadius: AppRadius.full,
              onPressed: status == AuctionStatus.live ? onJoin : null,
            ),
          ],
        ),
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
            padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.sm, AppSpacings.md, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonLines(widthFactors: [0.25], fontSize: 12),
                const AppSpacer.sm(),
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
                card(5),
                const AppSpacer.md(),
                card(1),
                const AppSpacer.md(),
                card(10),
                const AppSpacer.md(),
                card(2),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
