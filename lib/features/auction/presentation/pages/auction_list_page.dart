import 'dart:async';

import 'package:emas/core/constants/app_elevations.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/constants/images.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/utils/app_form_utils.dart';
import 'package:emas/core/utils/currency_formatter.dart';
import 'package:emas/features/auction/domain/entities/auction_list_item.dart';
import 'package:emas/features/auction/presentation/bloc/auction_list/auction_list_bloc.dart';
import 'package:emas/features/auction/presentation/widgets/participation_badge.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/widgets/navigation/app_navigation.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/bottomsheets/app_bottom_sheet.dart';
import 'package:emas/shared/widgets/buttons/app_button.dart';
import 'package:emas/shared/widgets/display/app_display.dart';
import 'package:emas/shared/widgets/input/app_text_field.dart';
import 'package:emas/shared/widgets/skeleton/skeleton_atoms.dart';
import 'package:emas/shared/widgets/skeleton/skeleton_molecules.dart';
import 'package:emas/shared/widgets/typography/app_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:emas/core/utils/navigation_extension.dart';

class AuctionListPage extends StatefulWidget {
  /// Jenis produk dari dashboard: `MM4` mobil, `MM2` motor; `null` semua.
  final String? productId;

  /// `live` / `upcoming` dari "Lihat Semua" di Ikut Lelang; `null` = keduanya.
  final String? status;

  const AuctionListPage({super.key, this.productId, this.status});

  @override
  State<AuctionListPage> createState() => _AuctionListPageState();
}

class _AuctionListPageState extends State<AuctionListPage> {
  final _searchController = TextEditingController();

  /// Pencarian dikirim ke server setelah user berhenti mengetik sebentar.
  Timer? _searchDebounce;
  static const _searchDelay = Duration(milliseconds: 400);

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(BuildContext context, String value) {
    final bloc = context.read<AuctionListBloc>();
    _searchDebounce?.cancel();
    _searchDebounce = Timer(_searchDelay, () => bloc.add(AuctionListSearchChanged(value)));
  }

  /// Ikon × : batalkan debounce dan langsung kembali ke daftar tanpa pencarian.
  void _clearSearch(BuildContext context) {
    _searchDebounce?.cancel();
    context.read<AuctionListBloc>().add(const AuctionListSearchChanged(''));
  }

  /// Pull-to-refresh: selesai saat bloc tidak lagi memuat ulang.
  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<AuctionListBloc>()..add(const AuctionListRefreshed());
    await bloc.stream.firstWhere((s) => !s.isRefreshing && s.status != AuctionListStatus.loading);
  }

  /// Sheet Urutkan → pilihan baru (`sort: null` bila Reset; `null` bila ditutup).
  Future<void> _showSortSheet(BuildContext context) async {
    final bloc = context.read<AuctionListBloc>();
    final result = await AppCustomBottomSheet.show<_SortResult>(
      context,
      title: 'Urutkan',
      content: _SortSheet(initial: bloc.state.sort),
    );
    if (result != null) bloc.add(AuctionListSortChanged(result.sort));
  }

  /// Sheet Filter → rentang harga baru (kosong = tanpa batas; Reset = hapus).
  Future<void> _showFilterSheet(BuildContext context) async {
    final bloc = context.read<AuctionListBloc>();
    final result = await AppCustomBottomSheet.show<_PriceRange>(
      context,
      title: 'Filter',
      content: _FilterSheet(initialMin: bloc.state.minimumPrice, initialMax: bloc.state.maximumPrice),
    );
    if (result != null) {
      bloc.add(AuctionListFilterChanged(minimumPrice: result.min, maximumPrice: result.max));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuctionListBloc>()..add(AuctionListStarted(productId: widget.productId, status: widget.status)),
      child: BlocBuilder<AuctionListBloc, AuctionListState>(
        builder: (context, state) {
          return AppScaffoldWrapper(
            backgroundColor: AppColors.background,
            appBar: _SearchAppBar(
              controller: _searchController,
              onChanged: (value) => _onSearchChanged(context, value),
              onClear: () => _clearSearch(context),
              onBack: () => context.popOrGo(),
            ),
            body: Column(
              children: [
                _FilterToolbar(
                  sortActive: state.sort != null,
                  // Urutan aktif ditampilkan di chip (mis. "Harga Terendah").
                  sortLabel: state.sort == null ? 'Urutkan' : _sortLabel(state.sort!),
                  filterActive: state.minimumPrice != null || state.maximumPrice != null,
                  onSortTap: () async => _showSortSheet(context),
                  onFilterTap: () async => _showFilterSheet(context),
                ),
                Expanded(child: _buildContent(context, state)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, AuctionListState state) {
    if (state.status == AuctionListStatus.loading || state.status == AuctionListStatus.initial) {
      return const _AuctionGridSkeleton();
    }

    final Widget body;
    if (state.status == AuctionListStatus.failure) {
      body = _ScrollableMessage(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(state.errorMessage ?? 'Gagal memuat data', textAlign: TextAlign.center),
            TextButton(
              onPressed: () => context.read<AuctionListBloc>().add(const AuctionListRefreshed()),
              child: const AppText('Coba lagi', color: AppColors.info500),
            ),
          ],
        ),
      );
    } else if (state.items.isEmpty) {
      body = _ScrollableMessage(child: state.hasSearchOrFilter ? const _EmptyState() : const _NoAuctionState());
    } else {
      body = _AuctionGrid(
        itemCount: state.items.length,
        itemBuilder: (context, index) => _AuctionGridCard(
          data: state.items[index],
          onTap: () async {
            final bloc = context.read<AuctionListBloc>();
            await context.push(AppRoutes.auctionDetailPath(state.items[index].id));
            // Kembali → status & tawaran user terbaru (tanpa skeleton).
            bloc.add(const AuctionListRefreshed());
          },
        ),
        // Halaman berikutnya: 2 kartu skeleton (satu baris) saat masih ada data.
        loadingItemCount: state.hasMore && !state.loadMoreFailed ? 2 : 0,
        onNearEnd: state.hasMore && !state.loadMoreFailed
            ? () => context.read<AuctionListBloc>().add(const AuctionListNextPageRequested())
            : null,
        footer: state.loadMoreFailed
            ? Padding(
                padding: const EdgeInsets.only(bottom: AppSpacings.md),
                child: Column(
                  children: [
                    const AppText('Gagal memuat lelang berikutnya', color: AppColors.textSecondary),
                    TextButton(
                      onPressed: () => context.read<AuctionListBloc>().add(const AuctionListNextPageRequested()),
                      child: const AppText('Coba lagi', color: AppColors.info500),
                    ),
                  ],
                ),
              )
            : null,
      );
    }

    return RefreshIndicator(onRefresh: () => _refresh(context), child: body);
  }
}

/// Pesan di tengah yang tetap bisa ditarik untuk refresh.
class _ScrollableMessage extends StatelessWidget {
  final Widget child;

  const _ScrollableMessage({required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(height: constraints.maxHeight, child: Center(child: child)),
      ),
    );
  }
}

/// Grid 2 kolom dengan ukuran kartu yang sama dengan [_AuctionGridCard].
///
/// [loadingItemCount] kartu skeleton ditambahkan di akhir (halaman berikutnya),
/// [onNearEnd] dipanggil saat scroll mendekati bawah, [footer] di bawah grid.
class _AuctionGrid extends StatelessWidget {
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final ScrollPhysics? physics;
  final int loadingItemCount;
  final VoidCallback? onNearEnd;
  final Widget? footer;

  const _AuctionGrid({
    required this.itemCount,
    required this.itemBuilder,
    this.physics,
    this.loadingItemCount = 0,
    this.onNearEnd,
    this.footer,
  });

  static const double _spacing = 12;
  static const double _loadMoreThreshold = 400;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - AppSpacings.md * 2 - _spacing) / 2;
        // Tinggi kartu seragam: gambar (rasio desain) + area teks tetap.
        final cardHeight = cardWidth / _AuctionGridCard.imageAspectRatio + _AuctionGridCard.infoHeightOf(context);
        final scrollView = CustomScrollView(
          physics: physics ?? const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.xs, AppSpacings.md, AppSpacings.md),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: _spacing,
                  mainAxisSpacing: _spacing,
                  mainAxisExtent: cardHeight,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      index < itemCount ? itemBuilder(context, index) : const _AuctionCardSkeleton(),
                  childCount: itemCount + loadingItemCount,
                ),
              ),
            ),
            if (footer != null) SliverToBoxAdapter(child: footer),
          ],
        );
        final onNearEnd = this.onNearEnd;
        if (onNearEnd == null) return scrollView;
        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < _loadMoreThreshold) onNearEnd();
            return false;
          },
          child: scrollView,
        );
      },
    );
  }
}

/// Skeleton grid saat daftar lelang dimuat.
class _AuctionGridSkeleton extends StatelessWidget {
  const _AuctionGridSkeleton();

  @override
  Widget build(BuildContext context) {
    return _AuctionGrid(
      itemCount: 0,
      loadingItemCount: 6,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (_, _) => const SizedBox.shrink(),
    );
  }
}

/// Satu kartu skeleton seukuran [_AuctionGridCard].
class _AuctionCardSkeleton extends StatelessWidget {
  const _AuctionCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SkeletonBox(
              width: double.infinity,
              height: double.infinity,
              borderRadius: 12,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(10, 10, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLines(widthFactors: [1, 0.6], fontSize: 12, lineHeight: 1.33),
                SizedBox(height: 4),
                SkeletonLines(widthFactors: [0.55], fontSize: 12),
                SizedBox(height: 4),
                SkeletonLines(widthFactors: [0.7], fontSize: 12),
                SizedBox(height: 4),
                SkeletonLines(widthFactors: [0.8], fontSize: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rentang harga hasil sheet Filter; `null` = tanpa batas.
typedef _PriceRange = ({int? min, int? max});

/// Hasil sheet Urutkan; `sort: null` = Reset (belum ada urutan).
typedef _SortResult = ({AuctionListSort? sort});

String _sortLabel(AuctionListSort sort) => switch (sort) {
      AuctionListSort.newest => 'Terbaru',
      AuctionListSort.lowestPrice => 'Harga Terendah',
      AuctionListSort.highestPrice => 'Harga Tertinggi',
    };

/// Isi sheet Urutkan: awalnya tidak ada yang dicentang; pilih lalu Terapkan.
/// Reset → hapus urutan.
class _SortSheet extends StatefulWidget {
  final AuctionListSort? initial;

  const _SortSheet({this.initial});

  @override
  State<_SortSheet> createState() => _SortSheetState();
}

class _SortSheetState extends State<_SortSheet> {
  late AuctionListSort? _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final sort in AuctionListSort.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: () => setState(() => _selected = sort),
            title: AppText(
              _sortLabel(sort),
              fontWeight: sort == _selected ? FontWeight.w600 : FontWeight.w400,
              color: sort == _selected ? AppColors.primary500 : AppColors.textPrimary,
            ),
            trailing: sort == _selected ? const Icon(Icons.check_rounded, color: AppColors.primary500) : null,
          ),
        const AppSpacer.md(),
        _SheetActions(
          onReset: () => Navigator.of(context).pop<_SortResult>((sort: null)),
          onApply: () => Navigator.of(context).pop<_SortResult>((sort: _selected)),
        ),
      ],
    );
  }
}

/// Isi sheet Filter: harga min–maks (pemisah ribuan). Reset → hapus filter.
class _FilterSheet extends StatefulWidget {
  final int? initialMin;
  final int? initialMax;

  const _FilterSheet({this.initialMin, this.initialMax});

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late final _minController = TextEditingController(text: _format(widget.initialMin));
  late final _maxController = TextEditingController(text: _format(widget.initialMax));
  String? _error;

  static String _format(int? value) => value == null ? '' : CurrencyFormatter.rupiah(value).replaceAll(RegExp(r'[^\d.]'), '');

  // Controller milik state sheet → dibuang setelah animasi tutup selesai.
  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  void _apply() {
    final min = AppInputFormatters.parseThousands(_minController.text);
    final max = AppInputFormatters.parseThousands(_maxController.text);
    if (min != null && max != null && min > max) {
      setState(() => _error = 'Harga minimum tidak boleh lebih besar dari harga maksimum');
      return;
    }
    Navigator.of(context).pop<_PriceRange>((min: min, max: max));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppText('Harga', variant: AppTextVariant.labelMedium, fontWeight: FontWeight.w600),
        const AppSpacer.sm(),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                controller: _minController,
                hint: 'Rp Min',
                keyboardType: TextInputType.number,
                inputFormatters: AppInputFormatters.thousands(),
                onChanged: (_) => setState(() => _error = null),
              ),
            ),
            const Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacings.sm), child: AppText('–')),
            Expanded(
              child: AppTextField(
                controller: _maxController,
                hint: 'Rp Maks',
                keyboardType: TextInputType.number,
                inputFormatters: AppInputFormatters.thousands(),
                onChanged: (_) => setState(() => _error = null),
              ),
            ),
          ],
        ),
        if (_error != null) ...[
          const AppSpacer.xs(),
          AppText(_error!, variant: AppTextVariant.bodySmall, color: AppColors.error500),
        ],
        const AppSpacer.lg(),
        _SheetActions(
          onReset: () => Navigator.of(context).pop<_PriceRange>((min: null, max: null)),
          onApply: _apply,
        ),
        const AppSpacer.md(),
      ],
    );
  }
}

/// Tombol Reset (outline) + Terapkan di bawah sheet Urutkan / Filter.
class _SheetActions extends StatelessWidget {
  final VoidCallback onReset;
  final VoidCallback onApply;

  const _SheetActions({required this.onReset, required this.onApply});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: AppButton(label: 'Reset', variant: AppButtonVariant.outlined, onPressed: onReset)),
        const SizedBox(width: AppSpacings.sm),
        Expanded(child: AppButton(label: 'Terapkan', onPressed: onApply)),
      ],
    );
  }
}

class _SearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onBack;

  const _SearchAppBar({
    required this.controller,
    required this.onChanged,
    required this.onClear,
    required this.onBack,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    // AppBar sudah menambahkan padding status bar sendiri — tidak perlu
    // margin atas tambahan (sebelumnya membuat jarak ganda).
    return AppBar(
      elevation: AppElevations.none,
      scrolledUnderElevation: AppElevations.none,
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      titleSpacing: AppSpacings.none,
      title: Row(
        children: [
          AppBackButton(onPressed: onBack),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpacings.md),
              child: _SearchBox(controller: controller, onChanged: onChanged, onClear: onClear),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kolom cari sesuai desain: putih, border abu tipis, radius 8, tinggi 40.
/// Ikon × muncul setelah ada teks → hapus teks & reset pencarian.
class _SearchBox extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBox({required this.controller, required this.onChanged, required this.onClear});

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: BorderSide(color: color),
      );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Cari',
          hintStyle: const TextStyle(fontSize: 14, color: AppColors.neutral400),
          prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.neutral400),
          prefixIconConstraints: const BoxConstraints(minWidth: 40),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: 'Hapus pencarian',
                    icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.neutral500),
                    onPressed: () {
                      controller.clear();
                      onClear();
                    },
                  ),
          ),
          suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          filled: true,
          fillColor: AppColors.white,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: _border(AppColors.neutral300),
          enabledBorder: _border(AppColors.neutral300),
          focusedBorder: _border(AppColors.primary500),
        ),
      ),
    );
  }
}

class _FilterToolbar extends StatelessWidget {
  final bool sortActive;
  final String sortLabel;
  final bool filterActive;
  final VoidCallback onSortTap;
  final VoidCallback onFilterTap;

  const _FilterToolbar({
    required this.sortActive,
    required this.sortLabel,
    required this.filterActive,
    required this.onSortTap,
    required this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.xs, AppSpacings.md, AppSpacings.sm),
        child: Row(
          children: [
            _ToolbarChip(label: sortLabel, active: sortActive, onTap: onSortTap),
            const SizedBox(width: AppSpacings.sm),
            _ToolbarChip(label: 'Filter', active: filterActive, onTap: onFilterTap),
          ],
        ),
      );
}

/// Chip kecil "Urutkan" / "Filter": putih berborder abu; kuning saat aktif.
class _ToolbarChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ToolbarChip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 4, 6, 4),
          decoration: BoxDecoration(
            color: active ? AppColors.primary50 : AppColors.white,
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(color: active ? AppColors.primary500 : AppColors.neutral300),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppText(
                label,
                variant: AppTextVariant.labelSmall,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
              const SizedBox(width: 2),
              const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.textPrimary),
            ],
          ),
        ),
      );
}

/// Kartu lelang di grid: gambar di atas; nama, harga, lokasi, tanggal.
class _AuctionGridCard extends StatelessWidget {
  /// Lebar : tinggi area gambar (desain ±138 × 97).
  static const double imageAspectRatio = 1.42;

  /// Tinggi area teks pada skala teks normal: padding 18 + judul 2 baris 32
  /// + harga ±17 + lokasi ±17 + tanggal ±17 + jarak 12, ditambah sedikit
  /// ruang aman agar tidak overflow karena perbedaan metrik font.
  static const double _infoHeight = 120;

  /// Tinggi area teks mengikuti pengaturan ukuran teks perangkat.
  static double infoHeightOf(BuildContext context) => MediaQuery.textScalerOf(context).scale(_infoHeight);

  static const double _radius = 12;

  final AuctionListItem data;
  final VoidCallback onTap;

  const _AuctionGridCard({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(_radius),
      elevation: 0,
      shadowColor: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(_radius),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(_radius),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gambar unit (skeleton saat memuat); abu-abu bila tidak ada.
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _cardImage(),
                    if (data.participation.hasBid)
                      Positioned(
                        left: 6,
                        top: 6,
                        right: 6,
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: ParticipationBadge(participation: data.participation),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                height: infoHeightOf(context),
                child: _cardInfo(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardImage() {
    return data.imageUrl == null
                    ? Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: AppColors.neutral200,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(_radius)),
                        ),
                      )
                    : AppImage(
                        src: data.imageUrl,
                        width: double.infinity,
                        height: double.infinity,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(_radius)),
                      );
  }

  Widget _cardInfo(BuildContext context) {
    return Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Selalu 2 baris agar posisi harga sejajar antar kartu.
                      SizedBox(
                        height: MediaQuery.textScalerOf(context).scale(32),
                        child: AppText(
                          data.name,
                          fontSize: 12,
                          height: 1.33,
                          color: AppColors.textDark,
                          maxLines: 2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AppText(
                        CurrencyFormatter.rupiah(data.price),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                        maxLines: 1,
                      ),
                      const SizedBox(height: 4),
                      _IconLine(icon: Icons.location_on_outlined, text: data.location),
                      const SizedBox(height: 4),
                      _IconLine(
                        icon: Icons.calendar_today_outlined,
                        text: data.time.isEmpty ? data.date : '${data.date}, ${data.time}',
                      ),
                    ],
                  ),
                );
  }
}

/// Ikon kecil + teks satu baris (lokasi / tanggal) di kartu lelang.
class _IconLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _IconLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textDark),
        const SizedBox(width: 4),
        Expanded(
          child: AppText(text, fontSize: 12, color: AppColors.textDark, maxLines: 1),
        ),
      ],
    );
  }
}

/// Belum ada lelang sama sekali untuk kategori ini (response kosong).
class _NoAuctionState extends StatelessWidget {
  const _NoAuctionState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacings.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ilustrasi: palu lelang di dalam lingkaran berlapis.
            Container(
              width: 140,
              height: 140,
              decoration: const BoxDecoration(color: AppColors.primary50, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary200, width: 2),
                ),
                alignment: Alignment.center,
                child: AppImage(
                  src: Images.gavelIcon,
                  width: 48,
                  height: 48,
                  fit: BoxFit.contain,
                  svgColorFilter: const ColorFilter.mode(AppColors.primary500, BlendMode.srcIn),
                ),
              ),
            ),
            const AppSpacer.lg(),
            const AppText(
              'Belum ada lelang saat ini',
              variant: AppTextVariant.titleSmall,
              fontWeight: FontWeight.w600,
              textAlign: TextAlign.center,
            ),
            const AppSpacer.xs(),
            const AppText(
              'Lelang yang akan datang atau sedang berlangsung akan tampil di sini. Coba cek lagi nanti, ya.',
              textAlign: TextAlign.center,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Ada lelang, tapi tidak cocok dengan pencarian/filter.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacings.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, size: 56, color: AppColors.neutral300),
          AppSpacer.md(),
          AppText(
            'Lelang tidak ditemukan',
            variant: AppTextVariant.titleSmall,
            fontWeight: FontWeight.w600,
            textAlign: TextAlign.center,
          ),
          AppSpacer.xs(),
          AppText(
            'Coba kata kunci lain atau ubah filter.',
            color: AppColors.textSecondary,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
