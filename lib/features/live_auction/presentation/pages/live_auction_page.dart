import 'dart:async';

import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/services/socket/app_socket_service.dart';
import 'package:emas/core/utils/currency_formatter.dart';
import 'package:emas/features/live_auction/domain/entities/live_auction_event.dart';
import 'package:emas/features/live_auction/presentation/bloc/live_auction_bloc.dart';
import 'package:emas/shared/widgets/display/live_badge.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:emas/core/utils/navigation_extension.dart';

// ─── Page ─────────────────────────────────────────────────────────────────────
//
// Live bidding: [LiveAuctionBloc] + `AppSocketService` (mock saat
// `AppConfig.useMock`, WebSocket sungguhan selain itu). Protokol:
// docs/api/live_auction.md.

class LiveAuctionPage extends StatelessWidget {
  final String auctionId;

  const LiveAuctionPage({super.key, required this.auctionId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LiveAuctionBloc>(
      create: (_) => getIt<LiveAuctionBloc>()..add(LiveAuctionStarted(auctionId: auctionId)),
      child: const _LiveAuctionView(),
    );
  }
}

class _LiveAuctionView extends StatefulWidget {
  const _LiveAuctionView();

  @override
  State<_LiveAuctionView> createState() => _LiveAuctionViewState();
}

class _LiveAuctionViewState extends State<_LiveAuctionView> with WidgetsBindingObserver {
  int _lastBidCount = 0;
  int _lastNoticeId = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Background → putus koneksi; kembali → sambung lagi (snapshot baru).
  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    final bloc = context.read<LiveAuctionBloc>();
    switch (lifecycle) {
      case AppLifecycleState.paused:
        bloc.add(const LiveAuctionPaused());
      case AppLifecycleState.resumed:
        bloc.add(const LiveAuctionResumed());
      default:
        break;
    }
  }

  void _handleSideEffects(BuildContext context, LiveAuctionState state) {
    // Pesan penolakan / timeout / koneksi dari bloc.
    if (state.noticeId != _lastNoticeId) {
      _lastNoticeId = state.noticeId;
      final notice = state.notice;
      if (notice != null) AppToast.show(notice, type: AppToastType.error);
    }

    // Toast ketika ada bid baru yang menyalip tawaran kita.
    if (state.bids.length > _lastBidCount) {
      final newest = state.bids.first;
      final gotOutbid = newest.type != BidderType.yourBid && state.bids.length > 1 && state.bids[1].type == BidderType.yourBid;

      if (gotOutbid) {
        AppToast.show(
          'Tawaran Anda disalip ${newest.bidderName} — ${CurrencyFormatter.rupiah(newest.amount)}',
          type: AppToastType.error,
        );
      }
    }
    _lastBidCount = state.bids.length;

    if (state.status == LiveAuctionStatus.ended && state.winningBid != null) {
      AppToast.show(
        'Lelang berakhir. Pemenang: ${state.winningBid!.bidderName} — ${CurrencyFormatter.rupiah(state.winningBid!.amount)}',
        duration: const Duration(seconds: 3),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LiveAuctionBloc, LiveAuctionState>(
      listener: _handleSideEffects,
      builder: (context, state) {
        return AppScaffoldWrapper(
          backgroundColor: AppColors.neutral50,
          appBar: AppPageBar(
            onBack: () => context.popOrGo(),
            title: 'Live Auction',
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacings.md),
                child: Center(child: _ConnectionStatusChip(state: state)),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // ── Lokasi + viewer count ────────────────────
                    _LocationBar(
                      location: state.location.isEmpty ? '-' : state.location,
                      viewerCount: state.viewerCount,
                    ),

                    // ── Lot + nama ──────────────────────────────
                    _LotHeader(
                      lot: state.lotNumber.isEmpty ? '-' : state.lotNumber,
                      itemName: state.auctionName.isEmpty ? '-' : state.auctionName,
                      year: state.year.isEmpty ? '' : 'Tahun ${state.year}',
                    ),

                    const SizedBox(height: AppSpacings.xs),

                    // ── Main card ───────────────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacings.md),
                      child: _MainInfoCard(state: state),
                    ),

                    const SizedBox(height: AppSpacings.lg),

                    // ── Penawaran Saat Ini ───────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacings.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const AppText(
                                'Penawaran Saat Ini',
                                variant: AppTextVariant.titleSmall,
                                fontWeight: FontWeight.w700,
                              ),
                              if (state.isLive) const LiveBadge(),
                            ],
                          ),
                          const SizedBox(height: AppSpacings.xs),
                          _IncrementInfo(state: state),
                          // Hitung mundur 15 detik terakhir, tepat di bawah info kelipatan.
                          if (state.status == LiveAuctionStatus.endingSoon && state.endsAt != null) ...[
                            const SizedBox(height: AppSpacings.sm),
                            _EndingSoonBanner(state: state),
                          ],
                          const SizedBox(height: AppSpacings.sm),
                          state.status == LiveAuctionStatus.connecting ? const _BidTableSkeleton() : _BidTable(bids: state.bids),
                          if (state.status == LiveAuctionStatus.error) ...[
                            const SizedBox(height: AppSpacings.sm),
                            AppText(
                              state.errorMessage ?? 'Tidak dapat masuk ke room lelang.',
                              color: AppColors.error500,
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacings.xl),
                  ],
                ),
              ),
              _BottomCTA(state: state),
            ],
          ),
        );
      },
    );
  }
}

// ─── Connection status chip ─────────────────────────────────────────────────

class _ConnectionStatusChip extends StatelessWidget {
  final LiveAuctionState state;

  const _ConnectionStatusChip({required this.state});

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final Color color;

    switch (state.connectionStatus) {
      case SocketConnectionStatus.connecting:
        label = 'Menghubungkan…';
        color = AppColors.neutral400;
      case SocketConnectionStatus.reconnecting:
        label = 'Menghubungkan ulang…';
        color = AppColors.warning500;
      case SocketConnectionStatus.connected:
        label = state.status == LiveAuctionStatus.ended ? 'Berakhir' : 'Terhubung';
        color = state.status == LiveAuctionStatus.ended ? AppColors.neutral400 : AppColors.success500;
      case SocketConnectionStatus.disconnected:
        label = 'Terputus';
        color = AppColors.error500;
    }

    return AppBadge(
      label: label,
      backgroundColor: color.withValues(alpha: 0.12),
      textColor: color,
    );
  }
}

// ─── Ending soon banner ──────────────────────────────────────────────────────

/// Hitung mundur dari `ends_at` (jam server, dikoreksi selisih jam HP).
class _EndingSoonBanner extends StatefulWidget {
  final LiveAuctionState state;

  const _EndingSoonBanner({required this.state});

  @override
  State<_EndingSoonBanner> createState() => _EndingSoonBannerState();
}

class _EndingSoonBannerState extends State<_EndingSoonBanner> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final secondsLeft = widget.state.remainingAt(DateTime.now())?.inSeconds ?? 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacings.md,
        vertical: AppSpacings.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.warning500.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.timer_outlined,
            size: 18,
            color: AppColors.warning500,
          ),
          const SizedBox(width: 6),
          AppText(
            'Lelang akan segera berakhir dalam $secondsLeft detik',
            variant: AppTextVariant.bodySmall,
            color: AppColors.warning500,
            fontWeight: FontWeight.w600,
          ),
        ],
      ),
    );
  }
}

// ─── Lokasi bar ───────────────────────────────────────────────────────────────

class _LocationBar extends StatelessWidget {
  final String location;
  final int viewerCount;

  const _LocationBar({required this.location, required this.viewerCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacings.md,
        AppSpacings.md,
        AppSpacings.md,
        AppSpacings.xs,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.location_on_outlined,
            size: 18,
            color: AppColors.textPrimary,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: AppText(
              location,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          // const Icon(
          //   Icons.visibility_outlined,
          //   size: 16,
          //   color: AppColors.textSecondary,
          // ),
          // const SizedBox(width: 4),
          // AppText(
          //   '$viewerCount menonton',
          //   variant: AppTextVariant.bodySmall,
          //   color: AppColors.textSecondary,
          // ),
        ],
      ),
    );
  }
}

// ─── Lot header ───────────────────────────────────────────────────────────────

class _LotHeader extends StatelessWidget {
  final String lot;
  final String itemName;
  final String year;

  const _LotHeader({
    required this.lot,
    required this.itemName,
    required this.year,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacings.md,
        AppSpacings.sm,
        AppSpacings.md,
        AppSpacings.sm,
      ),
      child: Row(
        children: [
          // LOT
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 9,
            ),
            decoration: const BoxDecoration(
              color: AppColors.primary500,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
            ),
            child: AppText(
              'Lot $lot',
              variant: AppTextVariant.labelLarge,
              fontWeight: FontWeight.w700,
              color: AppColors.white,
            ),
          ),

          const SizedBox(width: 10),

          // NAMA + TAHUN
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  itemName,
                  variant: AppTextVariant.titleSmall,
                  fontWeight: FontWeight.w700,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                AppText(
                  year,
                  variant: AppTextVariant.bodySmall,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Main info card ───────────────────────────────────────────────────────────

class _MainInfoCard extends StatelessWidget {
  final LiveAuctionState state;

  const _MainInfoCard({
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ============================================================
        // LEFT COLUMN
        // ============================================================
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _vehicleImage(context),
              const SizedBox(height: 8),
              _priceCard(state),
            ],
          ),
        ),

        const SizedBox(width: 10),

        // ============================================================
        // RIGHT COLUMN
        // ============================================================
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _specCard(),
              const SizedBox(height: 10),
              _gradeCard(),
            ],
          ),
        ),
      ],
    );
  }

  /// Foto utama dari detail lelang; tap → layar penuh (bisa di-zoom).
  Widget _vehicleImage(BuildContext context) {
    if (state.detailLoading) return const SkeletonBox(width: double.infinity, height: 115, borderRadius: 12);
    final images = state.detail?.imageUrls ?? const <String>[];
    final placeholder = Container(
      height: 115,
      decoration: BoxDecoration(color: AppColors.neutral200, borderRadius: BorderRadius.circular(12)),
      child: const Center(child: Icon(Icons.directions_car_rounded, size: 48, color: AppColors.neutral400)),
    );
    if (images.isEmpty) return placeholder;
    return GestureDetector(
      onTap: () => unawaited(AppPhotoViewer.show(context, src: images.first, title: state.auctionName)),
      child: AppImage(
        src: images.first,
        width: double.infinity,
        height: 115,
        borderRadius: BorderRadius.circular(12),
        errorWidget: placeholder,
      ),
    );
  }

  /// Spesifikasi ringkas: No. Polisi, Kilometer, Masa Berlaku STNK dari
  /// `specs` detail lelang (bila tidak ada, 3 spesifikasi pertama).
  List<({String label, String value})> get _specs {
    final specs = state.detail?.specs ?? const [];
    String? valueOf(String label) =>
        specs.where((s) => s.label.toLowerCase() == label.toLowerCase()).map((s) => s.value).firstOrNull;
    final km = valueOf('Kilometer');
    final picked = [
      if (valueOf('No Polisi') case final v?) (label: 'No. Polisi', value: v),
      if (km != null) (label: 'Kilometer', value: km.toUpperCase().contains('KM') ? km : '$km KM'),
      if (valueOf('Tanggal STNK') ?? valueOf('Masa Berlaku STNK') case final v?) (label: 'Masa Berlaku STNK', value: v),
    ];
    if (picked.isNotEmpty) return picked;
    return [for (final s in specs.take(3)) (label: s.label, value: s.value)];
  }

  Widget _specCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        10,
        0,
        10,
        8,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.neutral200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TITLE
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              vertical: 8,
            ),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.neutral200,
                ),
              ),
            ),
            child: const AppText(
              'Spesifikasi Kendaraan',
              variant: AppTextVariant.labelMedium,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 8),

          if (state.detailLoading)
            for (var i = 0; i < 3; i++)
              const Padding(
                padding: EdgeInsets.only(bottom: 5),
                child: SkeletonLines(widthFactors: [0.5, 0.8], fontSize: 12),
              )
          else if (_specs.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 5),
              child: AppText('-', variant: AppTextVariant.labelLarge),
            )
          else
            for (final spec in _specs) _SpecItem(label: spec.label, value: spec.value),
        ],
      ),
    );
  }

  Widget _priceCard(LiveAuctionState state) {
    final isConnecting = state.status == LiveAuctionStatus.connecting;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.neutral200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            'Harga Dasar',
            variant: AppTextVariant.labelSmall,
            color: AppColors.textPrimary,
          ),
          const SizedBox(height: 2),
          isConnecting
              ? const SkeletonText(
                  width: 120,
                  height: 20,
                )
              : AppText(
                  CurrencyFormatter.rupiah(state.basePrice),
                  variant: AppTextVariant.titleSmall,
                  fontWeight: FontWeight.w800,
                ),
          const SizedBox(height: 6),
          const AppText(
            'Harga Penawaran Sekarang',
            variant: AppTextVariant.labelSmall,
            color: AppColors.textPrimary,
          ),
          const SizedBox(height: 2),
          isConnecting
              ? const SkeletonText(
                  width: 120,
                  height: 20,
                )
              : AppText(
                  CurrencyFormatter.rupiah(state.currentPrice),
                  variant: AppTextVariant.titleSmall,
                  fontWeight: FontWeight.w800,
                ),
        ],
      ),
    );
  }

  /// Grade dari detail lelang, 2 kolom (Interior, Eksterior, Rangka, Mesin …).
  Widget _gradeCard() {
    final grades = state.detail?.grades ?? const [];
    final Widget content;
    if (state.detailLoading) {
      content = const SkeletonLines(widthFactors: [1, 1], fontSize: 14);
    } else if (grades.isEmpty) {
      content = const Padding(
        padding: EdgeInsets.symmetric(vertical: 6),
        child: AppText('Grade belum tersedia', variant: AppTextVariant.labelSmall, color: AppColors.textSecondary),
      );
    } else {
      content = Column(
        children: [
          for (var i = 0; i < grades.length; i += 2) ...[
            if (i > 0) const AppSpacer.xs(),
            Row(
              children: [
                Expanded(child: _GradeItem(label: grades[i].name, value: grades[i].grade)),
                Expanded(
                  child: i + 1 < grades.length
                      ? _GradeItem(label: grades[i + 1].name, value: grades[i + 1].grade)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ],
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: content,
    );
  }
}

// ─── Spec item ────────────────────────────────────────────────────────────────

class _SpecItem extends StatelessWidget {
  final String label;
  final String value;

  const _SpecItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 5,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            label,
            variant: AppTextVariant.labelSmall,
            color: AppColors.textPrimary,
          ),
          const SizedBox(height: 1),
          AppText(
            value,
            variant: AppTextVariant.labelLarge,
            fontWeight: FontWeight.w700,
          ),
        ],
      ),
    );
  }
}

// ─── Grade item ───────────────────────────────────────────────────────────────

class _GradeItem extends StatelessWidget {
  final String label;
  final String value;

  const _GradeItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AppSpacer.xs(
          horizontal: true,
        ),
        AppText(
          label,
          variant: AppTextVariant.labelSmall,
          color: AppColors.textPrimary,
        ),
        const Spacer(),
        AppText(
          value,
          variant: AppTextVariant.labelLarge,
          fontWeight: FontWeight.w800,
        ),
        const AppSpacer.xs(
          horizontal: true,
        ),
      ],
    );
  }
}

// ─── Bid table skeleton (dipakai saat status connecting) ──────────────────────

class _BidTableSkeleton extends StatelessWidget {
  const _BidTableSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacings.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: Column(
        children: List.generate(
          4,
          (i) => const Padding(
            padding: EdgeInsets.only(bottom: AppSpacings.sm),
            child: Row(
              children: [
                Expanded(flex: 2, child: SkeletonText(height: 14)),
                SizedBox(width: AppSpacings.sm),
                Expanded(flex: 3, child: SkeletonText(height: 14)),
                SizedBox(width: AppSpacings.sm),
                Expanded(flex: 2, child: SkeletonText(height: 14)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Bid table ────────────────────────────────────────────────────────────────

/// "Tawar dengan kelipatan Rp500.000 dari nilai top bidder" (`min_increment`).
class _IncrementInfo extends StatelessWidget {
  final LiveAuctionState state;

  const _IncrementInfo({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.minIncrement <= 0) return const SkeletonLines(widthFactors: [0.7], fontSize: 12);
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textPrimary);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          const TextSpan(text: 'Tawar dengan kelipatan '),
          TextSpan(
            text: CurrencyFormatter.rupiah(state.minIncrement),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const TextSpan(text: ' dari nilai top bidder'),
        ],
      ),
    );
  }
}

/// Tabel 5 penawaran teratas: kolom kiri label (COUNT, Floor Bidder,
/// Online Bidder), kolom kanan nominal + jenis penawar; baris "Your Bid"
/// diberi latar krem.
class _BidTable extends StatelessWidget {
  final List<BidEntry> bids;

  const _BidTable({
    required this.bids,
  });

  static const _labels = ['COUNT', 'Floor Bidder', 'Online Bidder'];

  @override
  Widget build(BuildContext context) {
    if (bids.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacings.lg),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.neutral200),
        ),
        child: const Center(
          child: AppText('Belum ada penawaran', color: AppColors.textPrimary),
        ),
      );
    }

    final top = bids.take(5).toList();
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kolom label (tanpa garis antar baris).
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (i, label) in _labels.indexed)
                        Padding(
                          padding: EdgeInsets.only(top: i == 0 ? 0 : (i == 1 ? 10 : 6)),
                          child: AppText(
                            label,
                            variant: i == 0 ? AppTextVariant.labelMedium : AppTextVariant.labelSmall,
                            fontWeight: i == 0 ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // Kolom penawaran.
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    for (final (i, bid) in top.indexed)
                      _BidRow(bid: bid, isFirst: i == 0, isLast: i == top.length - 1),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BidRow extends StatelessWidget {
  final BidEntry bid;
  final bool isFirst;
  final bool isLast;

  const _BidRow({
    required this.bid,
    required this.isFirst,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final isYourBid = bid.type == BidderType.yourBid;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: isYourBid ? const Color(0xFFF8F1E9) : AppColors.white,
        border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.neutral200)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: AppText(
              CurrencyFormatter.rupiah(bid.amount),
              variant: isFirst ? AppTextVariant.titleSmall : AppTextVariant.labelLarge,
              fontWeight: isFirst ? FontWeight.w800 : FontWeight.w700,
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: AppText(
                bid.type.label,
                variant: AppTextVariant.bodySmall,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// class _BidHistoryRow extends StatelessWidget {
//   final BidEntry bid;
//   final bool isLast;
//
//   const _BidHistoryRow({
//     required this.bid,
//     required this.isLast,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final isYourBid = bid.type == BidderType.yourBid;
//
//     return Container(
//       width: double.infinity,
//       decoration: BoxDecoration(
//         color: isYourBid ? const Color(0xFFF8F1E9) : AppColors.white,
//         border: isLast
//             ? null
//             : const Border(
//                 top: BorderSide(
//                   color: AppColors.neutral200,
//                 ),
//               ),
//       ),
//       padding: const EdgeInsets.symmetric(
//         horizontal: 14,
//         vertical: 10,
//       ),
//       child: Row(
//         children: [
//           // LEFT EMPTY SPACE
//           const Expanded(
//             flex: 2,
//             child: SizedBox(),
//           ),
//
//           // BID AMOUNT
//           Expanded(
//             flex: 3,
//             child: AppText(
//               _rp(bid.amount),
//               variant: AppTextVariant.labelLarge,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//
//           // BIDDER
//           Expanded(
//             flex: 2,
//             child: Align(
//               alignment: Alignment.centerRight,
//               child: AppText(
//                 isYourBid ? 'Your Bid' : 'Online Bidder',
//                 variant: AppTextVariant.bodySmall,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
// ─── Bottom CTA ───────────────────────────────────────────────────────────────

class _BottomCTA extends StatelessWidget {
  final LiveAuctionState state;

  const _BottomCTA({required this.state});

  @override
  Widget build(BuildContext context) {
    final canBid = state.canBid;
    final label = switch (state.status) {
      LiveAuctionStatus.ended => 'Lelang Berakhir',
      LiveAuctionStatus.connecting => 'Menghubungkan…',
      LiveAuctionStatus.error => 'Tidak Dapat Menawar',
      _ when state.connectionStatus != SocketConnectionStatus.connected => 'Menunggu koneksi…',
      // Nominal = top bidder + kelipatan (`min_next_bid`), lihat info di atas tabel.
      _ => state.lotNumber.isEmpty ? 'Tawar' : 'Tawar Lot ${state.lotNumber}',
    };

    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.fromLTRB(
        AppSpacings.md,
        AppSpacings.sm,
        AppSpacings.md,
        AppSpacings.lg,
      ),
      child: AppButton(
        label: label,
        size: AppButtonSize.large,
        borderRadius: AppRadius.full,
        isLoading: state.isPlacingBid,
        onPressed: canBid
            ? () => context.read<LiveAuctionBloc>().add(
                  LiveAuctionBidPlaced(amount: state.nextBidAmount),
                )
            : null,
      ),
    );
  }
}
