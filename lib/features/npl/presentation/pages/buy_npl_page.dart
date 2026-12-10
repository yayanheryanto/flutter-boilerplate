import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/constants/app_elevations.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/constants/images.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/utils/currency_formatter.dart';
import 'package:emas/features/npl/domain/entities/npl_cart_item.dart';
import 'package:emas/features/npl/domain/entities/npl_product.dart';
import 'package:emas/features/npl/presentation/bloc/buy_npl/buy_npl_cubit.dart';
import 'package:emas/features/npl/presentation/bloc/npl_product/npl_product_cubit.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Jenis NPL (statis): `product_id`, label, ikon. Harga & lokasi dari API
/// saat kartu ditekan.
final _products = [
  (id: 'MM4', name: 'Mobil', icon: Images.carIcon),
  (id: 'MM2', name: 'Motor', icon: Images.motorcycleIcon),
];

/// Beli NPL: pilih Mobil / Motor → bottom sheet (lokasi lelang, jumlah; harga
/// & lokasi dari `GET /npl/products/{product_id}`) → badge jumlah di kartu →
/// "Lanjut Pembayaran {total}".
class BuyNplPage extends StatelessWidget {
  const BuyNplPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<BuyNplCubit>(),
      child: BlocBuilder<BuyNplCubit, BuyNplState>(
        builder: (context, state) {
          return AppScaffoldWrapper(
            backgroundColor: AppColors.white,
            appBar: const AppPageBar(elevation: AppElevations.xs, title: 'Beli NPL'),
            body: Column(
              children: [
                Expanded(child: Center(child: _ProductGrid(state: state))),
                if (state.totalQuantity > 0) _CheckoutBar(total: state.totalAmount, items: state.items),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProductGrid extends StatelessWidget {
  final BuyNplState state;

  const _ProductGrid({required this.state});

  Future<void> _openSheet(BuildContext context, ({String id, String name, String icon}) product) async {
    final cart = context.read<BuyNplCubit>();
    final result = await AppCustomBottomSheet.show<NplCartItem>(
      context,
      title: 'Beli NPL ${product.name}',
      content: BlocProvider(
        create: (_) {
          final cubit = getIt<NplProductCubit>();
          unawaited(cubit.load(product.id));
          return cubit;
        },
        child: _NplSheet(productId: product.id, productName: product.name, cart: cart.state),
      ),
    );
    if (result != null) cart.setItem(result);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacings.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final (i, product) in _products.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpacings.md),
            Flexible(
              child: _ProductCard(
                name: product.name,
                icon: product.icon,
                quantity: state.quantityOf(product.id),
                onTap: () => unawaited(_openSheet(context, product)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Kartu Mobil / Motor; badge kuning = jumlah NPL di keranjang.
class _ProductCard extends StatelessWidget {
  final String name;
  final String icon;
  final int quantity;
  final VoidCallback onTap;

  const _ProductCard({required this.name, required this.icon, required this.quantity, required this.onTap});

  static const double size = 156;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: size),
      child: AspectRatio(
        aspectRatio: 1,
        child: Material(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: quantity > 0 ? AppColors.primary500 : AppColors.neutral300),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 56,
                          child: Center(child: AppImage(src: icon, width: 56)),
                        ),
                        const AppSpacer.md(),
                        AppText(
                          name,
                          variant: AppTextVariant.titleSmall,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ],
                    ),
                  ),
                  if (quantity > 0)
                    Positioned(
                      right: 10,
                      bottom: 10,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 20),
                        height: 20,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.primary500,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: AppText(
                          '$quantity',
                          variant: AppTextVariant.labelSmall,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet Beli NPL: lokasi lelang, tanggal lelang, jumlah, harga &
/// subtotal. Mengembalikan baris keranjang (jumlah 0 = hapus baris itu).
class _NplSheet extends StatelessWidget {
  final String productId;
  final String productName;
  final BuyNplState cart;

  const _NplSheet({required this.productId, required this.productName, required this.cart});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NplProductCubit, NplProductState>(
      builder: (context, state) => switch (state.status) {
        NplProductStatus.loading => const Padding(
            padding: EdgeInsets.only(bottom: AppSpacings.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SkeletonBox(width: double.infinity, height: 48, borderRadius: AppRadius.md),
                SizedBox(height: AppSpacings.md),
                SkeletonBox(width: double.infinity, height: 48, borderRadius: AppRadius.md),
                SizedBox(height: AppSpacings.lg),
                SkeletonLines(widthFactors: [1, 1, 0.6]),
                SizedBox(height: AppSpacings.lg),
                SkeletonBox(width: double.infinity, height: 48, borderRadius: AppRadius.full),
              ],
            ),
          ),
        NplProductStatus.failure => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacings.md),
            child: _ErrorView(
              message: state.errorMessage,
              onRetry: () => unawaited(context.read<NplProductCubit>().load(productId)),
            ),
          ),
        NplProductStatus.loaded => _NplForm(product: state.product!, productName: productName, cart: cart),
      },
    );
  }
}

class _NplForm extends StatefulWidget {
  final NplProduct product;
  final String productName;
  final BuyNplState cart;

  const _NplForm({required this.product, required this.productName, required this.cart});

  @override
  State<_NplForm> createState() => _NplFormState();
}

class _NplFormState extends State<_NplForm> {
  static final _dateFormat = DateFormat('d MMMM yyyy · HH.mm', 'id_ID');

  NplBranch? _branch;
  NplSchedule? _schedule;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    // Mulai dari baris yang sudah ada di keranjang (bila ada).
    final existing = widget.cart.firstItemOf(widget.product.productId);
    if (existing == null) return;
    final branch = widget.product.branches.where((b) => b.code == existing.branchCode).firstOrNull;
    if (branch == null) return;
    _branch = branch;
    _selectSchedule(branch.schedules.where((s) => s.id == existing.scheduleId).firstOrNull);
  }

  int get _inCart => _schedule == null ? 0 : widget.cart.quantityAt(widget.product.productId, _schedule!.id);

  void _selectBranch(NplBranch? branch) {
    _branch = branch;
    _selectSchedule(null);
  }

  void _selectSchedule(NplSchedule? schedule) {
    _schedule = schedule;
    final existing = _inCart;
    _quantity = existing > 0 ? existing : 1;
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final branch = _branch;
    // Jadwal yang sudah di keranjang boleh diturunkan ke 0 (hapus).
    final minQuantity = _inCart > 0 ? 0 : 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppDropdownField<NplBranch>(
          label: 'Lokasi Lelang',
          hint: 'Pilih lokasi lelang',
          value: branch,
          items: product.branches,
          itemLabel: (b) => b.name,
          onChanged: (b) => setState(() => _selectBranch(b)),
        ),
        const SizedBox(height: AppSpacings.md),
        AppDropdownField<NplSchedule>(
          // Ganti key saat lokasi berubah agar pilihan tanggal ter-reset.
          key: ValueKey(branch?.code),
          label: 'Tanggal Lelang',
          hint: branch == null ? 'Pilih lokasi lelang dulu' : 'Pilih tanggal lelang',
          value: _schedule,
          items: branch?.schedules ?? const [],
          itemLabel: (s) => '${_dateFormat.format(s.startAt)} WIB',
          enabled: branch != null,
          onChanged: (s) => setState(() => _selectSchedule(s)),
        ),
        const SizedBox(height: AppSpacings.lg),
        Row(
          children: [
            const Expanded(child: AppText('Jumlah NPL', fontWeight: FontWeight.w500)),
            _StepperButton(
              icon: Icons.remove_rounded,
              onTap: _quantity > minQuantity ? () => setState(() => _quantity--) : null,
            ),
            SizedBox(
              width: 40,
              child: AppText(
                '$_quantity',
                textAlign: TextAlign.center,
                variant: AppTextVariant.titleSmall,
                fontWeight: FontWeight.w700,
              ),
            ),
            _StepperButton(
              icon: Icons.add_rounded,
              onTap: _quantity < product.maxQuantity ? () => setState(() => _quantity++) : null,
            ),
          ],
        ),
        const SizedBox(height: 4),
        AppText(
          'Maksimal ${product.maxQuantity} NPL per jadwal',
          variant: AppTextVariant.labelSmall,
          color: AppColors.textSecondary,
        ),
        const SizedBox(height: AppSpacings.md),
        const Divider(height: 1, color: AppColors.neutral200),
        const SizedBox(height: AppSpacings.md),
        _PriceRow(label: 'Harga per NPL', value: product.price),
        const SizedBox(height: AppSpacings.sm),
        _PriceRow(label: 'Subtotal', value: product.price * _quantity, emphasize: true),
        const SizedBox(height: AppSpacings.lg),
        AppButton(
          label: _quantity == 0 ? 'Hapus dari Keranjang' : 'Simpan',
          borderRadius: AppRadius.full,
          // Lokasi & tanggal wajib dipilih.
          onPressed: branch == null || _schedule == null
              ? null
              : () => Navigator.of(context).pop(
                    NplCartItem(
                      productId: product.productId,
                      productName: widget.productName,
                      branchCode: branch.code,
                      branchName: branch.name,
                      scheduleId: _schedule!.id,
                      scheduleStartAt: _schedule!.startAt,
                      price: product.price,
                      quantity: _quantity,
                    ),
                  ),
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _StepperButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: AppColors.neutral100, shape: BoxShape.circle),
        child: Icon(icon, size: 18, color: enabled ? AppColors.textPrimary : AppColors.neutral400),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final int value;
  final bool emphasize;

  const _PriceRow({required this.label, required this.value, this.emphasize = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText(
          label,
          color: emphasize ? AppColors.textPrimary : AppColors.textSecondary,
          fontWeight: emphasize ? FontWeight.w600 : FontWeight.w400,
        ),
        AppText(
          CurrencyFormatter.rupiah(value),
          variant: emphasize ? AppTextVariant.titleSmall : AppTextVariant.bodyMedium,
          fontWeight: FontWeight.w700,
        ),
      ],
    );
  }
}

/// Tombol bawah: "Lanjut Pembayaran" + total (tanpa "Rp", sesuai desain) →
/// halaman Konfirmasi Pembelian NPL.
class _CheckoutBar extends StatelessWidget {
  final int total;
  final List<NplCartItem> items;

  const _CheckoutBar({required this.total, required this.items});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.sm, AppSpacings.md, AppSpacings.md),
        child: Material(
          color: AppColors.primary500,
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.full),
            onTap: () => unawaited(context.push(AppRoutes.buyNplDetail, extra: items)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacings.lg, vertical: 14),
              child: Row(
                children: [
                  const Expanded(child: AppText('Lanjut Pembayaran', fontWeight: FontWeight.w700)),
                  AppText(
                    CurrencyFormatter.rupiah(total).replaceFirst('Rp', '').trim(),
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppText(message ?? 'Gagal memuat data NPL', textAlign: TextAlign.center, color: AppColors.textSecondary),
        TextButton(onPressed: onRetry, child: const AppText('Coba lagi', color: AppColors.info500)),
      ],
    );
  }
}
