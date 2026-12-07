import 'package:emas/core/constants/app_elevations.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/utils/currency_formatter.dart';
import 'package:emas/features/auction/domain/entities/auction_list_item.dart';
import 'package:emas/features/auction/presentation/bloc/auction_list/auction_list_bloc.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/widgets/navigation/app_navigation.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/bottomsheets/app_bottom_sheet.dart';
import 'package:emas/shared/widgets/buttons/app_button.dart';
import 'package:emas/shared/widgets/display/app_display.dart';
import 'package:emas/shared/widgets/input/app_text_field.dart';
import 'package:emas/shared/widgets/typography/app_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:emas/core/utils/navigation_extension.dart';

class AuctionListPage extends StatefulWidget {
  /// Jenis produk dari dashboard: `MM4` mobil, `MM2` motor; `null` semua.
  final String? productId;

  const AuctionListPage({super.key, this.productId});

  @override
  State<AuctionListPage> createState() => _AuctionListPageState();
}

class _AuctionListPageState extends State<AuctionListPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showSortSheet(BuildContext context) async {
    final bloc = context.read<AuctionListBloc>();
    await AppCustomBottomSheet.show<void>(
      context,
      title: 'Urutkan',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: AuctionListSort.values.map((sort) {
          final selected = bloc.state.sort == sort;
          final label = switch (sort) {
            AuctionListSort.newest => 'Terbaru',
            AuctionListSort.lowestPrice => 'Harga Terendah',
            AuctionListSort.highestPrice => 'Harga Tertinggi',
          };
          return ListTile(
            onTap: () {
              bloc.add(AuctionListSortChanged(sort));
              Navigator.pop(context);
            },
            title: AppText(
              label,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? AppColors.primary500 : AppColors.textPrimary,
            ),
            trailing: selected ? const Icon(Icons.check_rounded, color: AppColors.primary500) : null,
          );
        }).toList(),
      ),
    );
  }

  Future<void> _showFilterSheet(BuildContext context) async {
    final bloc = context.read<AuctionListBloc>();
    final minController = TextEditingController(text: bloc.state.minimumPrice?.toString());
    final maxController = TextEditingController(text: bloc.state.maximumPrice?.toString());

    try {
      await AppCustomBottomSheet.show<void>(
        context,
        title: 'Filter',
        content: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacings.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppText('Harga', variant: AppTextVariant.labelMedium, fontWeight: FontWeight.w600),
              const AppSpacer.sm(),
              Row(
                children: [
                  Expanded(child: AppTextField(controller: minController, hint: 'Min', keyboardType: TextInputType.number)),
                  const Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacings.sm), child: AppText('–')),
                  Expanded(child: AppTextField(controller: maxController, hint: 'Maks', keyboardType: TextInputType.number)),
                ],
              ),
              const AppSpacer.lg(),
              AppButton(
                label: 'Terapkan Filter',
                onPressed: () {
                  bloc.add(
                    AuctionListFilterChanged(
                      minimumPrice: int.tryParse(minController.text),
                      maximumPrice: int.tryParse(maxController.text),
                    ),
                  );
                  context.pop();
                },
              ),
            ],
          ),
        ),
      );
    } finally {
      minController.dispose();
      maxController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuctionListBloc>()..add(AuctionListStarted(productId: widget.productId)),
      child: BlocBuilder<AuctionListBloc, AuctionListState>(
        builder: (context, state) {
          return AppScaffoldWrapper(
            backgroundColor: AppColors.background,
            appBar: _SearchAppBar(
              controller: _searchController,
              onChanged: (value) => context.read<AuctionListBloc>().add(AuctionListSearchChanged(value)),
              onBack: () => context.popOrGo(),
            ),
            body: Column(
              children: [
                _FilterToolbar(
                  sortActive: state.sort != AuctionListSort.newest,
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
    if (state.status == AuctionListStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == AuctionListStatus.failure) {
      return Center(child: AppText(state.errorMessage ?? 'Gagal memuat data'));
    }
    if (state.items.isEmpty) return const _EmptyState();

    return LayoutBuilder(
      builder: (context, constraints) {
        const crossSpacing = 12.0;
        final cardWidth = (constraints.maxWidth - AppSpacings.md * 2 - crossSpacing) / 2;
        // Tinggi kartu seragam: gambar (rasio desain) + area teks tetap,
        // judul selalu memakan 2 baris.
        final cardHeight = cardWidth / _AuctionGridCard.imageAspectRatio + _AuctionGridCard.infoHeightOf(context);
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.xs, AppSpacings.md, AppSpacings.md),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: crossSpacing,
            mainAxisSpacing: crossSpacing,
            mainAxisExtent: cardHeight,
          ),
          itemCount: state.items.length,
          itemBuilder: (context, index) => _AuctionGridCard(
            data: state.items[index],
            onTap: () async => context.push(AppRoutes.auctionDetailPath(state.items[index].id)),
          ),
        );
      },
    );
  }
}

class _SearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onBack;

  const _SearchAppBar({required this.controller, required this.onChanged, required this.onBack});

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
              child: _SearchBox(controller: controller, onChanged: onChanged),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kolom cari sesuai desain: putih, border abu tipis, radius 8, tinggi 40.
class _SearchBox extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchBox({required this.controller, required this.onChanged});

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
  final bool filterActive;
  final VoidCallback onSortTap;
  final VoidCallback onFilterTap;

  const _FilterToolbar({
    required this.sortActive,
    required this.filterActive,
    required this.onSortTap,
    required this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.xs, AppSpacings.md, AppSpacings.sm),
        child: Row(
          children: [
            _ToolbarChip(label: 'Urutkan', active: sortActive, onTap: onSortTap),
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
                child: data.imageUrl == null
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
                      ),
              ),
              SizedBox(
                height: infoHeightOf(context),
                child: Padding(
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
                ),
              ),
            ],
          ),
        ),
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

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, size: 56, color: AppColors.neutral300),
          AppSpacer.sm(),
          AppText('Tidak ada lelang ditemukan', color: AppColors.textSecondary),
        ],
      ),
    );
  }
}
