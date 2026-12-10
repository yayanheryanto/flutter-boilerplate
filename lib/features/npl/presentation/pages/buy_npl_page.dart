import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/constants/app_elevations.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/constants/images.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/utils/currency_formatter.dart';
import 'package:emas/features/npl/domain/entities/npl_product.dart';
import 'package:emas/features/npl/presentation/bloc/buy_npl/buy_npl_cubit.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Ikon per `product_id`.
final _productIcons = {
  'MM4': Images.carIcon,
  'MM2': Images.motorcycleIcon,
};

/// Beli NPL: pilih Mobil / Motor → atur jumlah di bottom sheet → badge jumlah
/// di kartu → "Lanjut Pembayaran {total}" ke halaman pembayaran.
class BuyNplPage extends StatelessWidget {
  const BuyNplPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<BuyNplCubit>();
        unawaited(cubit.load());
        return cubit;
      },
      child: BlocBuilder<BuyNplCubit, BuyNplState>(
        builder: (context, state) {
          return AppScaffoldWrapper(
            backgroundColor: AppColors.white,
            appBar: const AppPageBar(elevation: AppElevations.xs, title: 'Beli NPL'),
            body: Column(
              children: [
                Expanded(
                  child: Center(
                    child: switch (state.status) {
                      BuyNplStatus.loading => const _ProductGridSkeleton(),
                      BuyNplStatus.failure => _ErrorView(
                          message: state.errorMessage,
                          onRetry: () => unawaited(context.read<BuyNplCubit>().load()),
                        ),
                      BuyNplStatus.loaded => _ProductGrid(state: state),
                    },
                  ),
                ),
                if (state.totalQuantity > 0) _CheckoutBar(total: state.totalAmount),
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

  Future<void> _editQuantity(BuildContext context, NplProduct product) async {
    final cubit = context.read<BuyNplCubit>();
    final quantity = await AppCustomBottomSheet.show<int>(
      context,
      title: 'Beli NPL ${product.name}',
      content: _QuantitySheet(product: product, initial: state.quantityOf(product.productId)),
    );
    if (quantity != null) cubit.setQuantity(product.productId, quantity);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacings.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final (i, product) in state.products.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpacings.md),
            Flexible(
              child: _ProductCard(
                product: product,
                quantity: state.quantityOf(product.productId),
                onTap: () => unawaited(_editQuantity(context, product)),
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
  final NplProduct product;
  final int quantity;
  final VoidCallback onTap;

  const _ProductCard({required this.product, required this.quantity, required this.onTap});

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
                          child: Center(child: AppImage(src: _productIcons[product.productId], width: 56)),
                        ),
                        const AppSpacer.md(),
                        AppText(
                          product.name,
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

/// Bottom sheet jumlah NPL; mengembalikan jumlah baru (0 = hapus).
class _QuantitySheet extends StatefulWidget {
  final NplProduct product;
  final int initial;

  const _QuantitySheet({required this.product, required this.initial});

  @override
  State<_QuantitySheet> createState() => _QuantitySheetState();
}

class _QuantitySheetState extends State<_QuantitySheet> {
  late int _quantity = widget.initial > 0 ? widget.initial : 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Expanded(child: AppText('Jumlah NPL', fontWeight: FontWeight.w500)),
            _StepperButton(
              icon: Icons.remove_rounded,
              onTap: _quantity > (widget.initial > 0 ? 0 : 1) ? () => setState(() => _quantity--) : null,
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
          'Maksimal ${product.maxQuantity} NPL',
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
          // Jumlah 0 (dari keranjang) → hapus.
          label: _quantity == 0 ? 'Hapus dari Keranjang' : 'Simpan',
          borderRadius: AppRadius.full,
          onPressed: () => Navigator.of(context).pop(_quantity),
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

/// Tombol bawah: "Lanjut Pembayaran" + total (tanpa "Rp", sesuai desain).
class _CheckoutBar extends StatelessWidget {
  final int total;

  const _CheckoutBar({required this.total});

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
            onTap: () => unawaited(context.push(AppRoutes.buyNplConfirmation, extra: total)),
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

class _ProductGridSkeleton extends StatelessWidget {
  const _ProductGridSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacings.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: SkeletonBox(width: _ProductCard.size, height: _ProductCard.size, borderRadius: AppRadius.lg)),
          SizedBox(width: AppSpacings.md),
          Flexible(child: SkeletonBox(width: _ProductCard.size, height: _ProductCard.size, borderRadius: AppRadius.lg)),
        ],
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
