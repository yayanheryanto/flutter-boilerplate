import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/constants/images.dart';
import 'package:emas/core/utils/currency_formatter.dart';
import 'package:emas/features/npl/domain/entities/npl_cart_item.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Ikon per `product_id`.
final _productIcons = {'MM4': Images.carIcon, 'MM2': Images.motorcycleIcon};

/// Konfirmasi Pembelian NPL: ringkasan setiap baris keranjang (lokasi,
/// tanggal, waktu, jumlah, harga, subtotal) sebelum ke pembayaran.
class BuyNplDetailPage extends StatelessWidget {
  final List<NplCartItem> items;

  const BuyNplDetailPage({super.key, required this.items});

  int get _total => items.fold(0, (sum, i) => sum + i.subtotal);

  @override
  Widget build(BuildContext context) {
    return AppScaffoldWrapper(
      backgroundColor: AppColors.white,
      appBar: const AppPageBar(title: 'Beli NPL'),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacings.md),
              children: [
                const AppText(
                  'Konfirmasi Pembelian NPL',
                  variant: AppTextVariant.titleSmall,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: 4),
                const AppText(
                  'Silakan cek kembali yang sudah Anda pilih sebelum lanjut ke pembayaran',
                  variant: AppTextVariant.bodySmall,
                  color: AppColors.textPrimary,
                ),
                const SizedBox(height: AppSpacings.md),
                for (final item in items) ...[
                  _OrderCard(item: item),
                  const SizedBox(height: AppSpacings.md),
                ],
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.sm, AppSpacings.md, AppSpacings.md),
              child: Material(
                color: AppColors.primary500,
                borderRadius: BorderRadius.circular(AppRadius.full),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  onTap: () => unawaited(context.push(AppRoutes.buyNplConfirmation, extra: items)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacings.lg, vertical: 14),
                    child: Row(
                      children: [
                        const Expanded(child: AppText('Lanjut Pembayaran', fontWeight: FontWeight.w700)),
                        AppText(
                          CurrencyFormatter.rupiah(_total).replaceFirst('Rp', 'Rp '),
                          fontWeight: FontWeight.w700,
                        ),
                      ],
                    ),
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

class _OrderCard extends StatelessWidget {
  final NplCartItem item;

  const _OrderCard({required this.item});

  static final _date = DateFormat('d MMMM yyyy', 'id_ID');
  static final _time = DateFormat('HH.mm', 'id_ID');

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.md, AppSpacings.md, 0),
            child: Row(
              children: [
                AppImage(src: _productIcons[item.productId], width: 28),
                const SizedBox(width: AppSpacings.sm),
                AppText(item.productName, variant: AppTextVariant.titleSmall, fontWeight: FontWeight.w700),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacings.md),
            child: Column(
              children: [
                _InfoRow(
                  left: ('Lokasi Lelang', item.branchName),
                  right: ('Kode Cabang', item.branchCode),
                ),
                const SizedBox(height: AppSpacings.sm),
                _InfoRow(
                  left: ('Tanggal Lelang', _date.format(item.scheduleStartAt)),
                  right: ('Waktu Lelang', '${_time.format(item.scheduleStartAt)} WIB'),
                ),
                const SizedBox(height: AppSpacings.sm),
                _InfoRow(
                  left: ('Jumlah NPL', '${item.quantity}'),
                  right: ('Harga per NPL', CurrencyFormatter.rupiah(item.price)),
                ),
              ],
            ),
          ),
          Container(
            color: AppColors.primary500,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacings.md, vertical: 10),
            child: Row(
              children: [
                const Expanded(child: AppText('Subtotal', fontWeight: FontWeight.w700)),
                AppText(CurrencyFormatter.rupiah(item.subtotal), fontWeight: FontWeight.w700),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final (String, String) left;
  final (String, String) right;

  const _InfoRow({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    Widget cell((String, String) data) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(data.$1, variant: AppTextVariant.labelSmall, color: AppColors.textSecondary),
              const SizedBox(height: 2),
              AppText(data.$2, variant: AppTextVariant.labelLarge, fontWeight: FontWeight.w700),
            ],
          ),
        );
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [cell(left), cell(right)]);
  }
}
