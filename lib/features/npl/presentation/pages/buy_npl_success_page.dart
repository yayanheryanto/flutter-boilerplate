import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/constants/app_elevations.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/constants/images.dart';
import 'package:emas/core/utils/currency_formatter.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/npl/domain/entities/npl_order.dart';
import 'package:emas/features/npl/presentation/bloc/npl_order/npl_order_cubit.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

final _productIcons = {'MM4': Images.carIcon, 'MM2': Images.motorcycleIcon};

/// Pembelian NPL Berhasil: ringkasan pembayaran + nomor NPL yang terbit,
/// dimuat dari `GET /npl/orders/{order_id}` (dibuka dari Cara Pembayaran
/// setelah tagihan dibayar). Tombol back / "Kembali ke Beranda" → dashboard.
class BuyNplSuccessPage extends StatelessWidget {
  final String orderId;

  const BuyNplSuccessPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NplOrderCubit>(
      create: (_) {
        final cubit = getIt<NplOrderCubit>();
        unawaited(cubit.load(orderId));
        return cubit;
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.go(AppRoutes.dashboard);
        },
        child: AppScaffoldWrapper(
          backgroundColor: AppColors.white,
          appBar: const AppPageBar(title: 'Beli NPL', showBackButton: false, elevation: AppElevations.xs),
          body: BlocBuilder<NplOrderCubit, NplOrderState>(
            builder: (context, state) => switch (state.status) {
              NplOrderStatus.loading => const Center(child: CircularProgressIndicator()),
              NplOrderStatus.failure => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(state.errorMessage ?? 'Gagal memuat pesanan', color: AppColors.textSecondary),
                      TextButton(
                        onPressed: () => unawaited(context.read<NplOrderCubit>().load(orderId)),
                        child: const AppText('Coba lagi', color: AppColors.info500),
                      ),
                    ],
                  ),
                ),
              NplOrderStatus.loaded => _SuccessBody(order: state.order!),
            },
          ),
        ),
      ),
    );
  }
}

class _SuccessBody extends StatelessWidget {
  final NplOrder order;

  const _SuccessBody({required this.order});

  static final _paidAt = DateFormat('d MMMM yyyy, HH.mm', 'id_ID');
  static final _schedule = DateFormat('d MMM yyyy · HH.mm', 'id_ID');

  @override
  Widget build(BuildContext context) {
    final paidAt = order.paidAt;
    return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacings.md),
                children: [
                  const SizedBox(height: AppSpacings.lg),
                  const Center(child: Icon(Icons.check_circle_rounded, size: 72, color: AppColors.success500)),
                  const SizedBox(height: AppSpacings.md),
                  const AppText(
                    'Pembelian NPL Berhasil',
                    variant: AppTextVariant.titleLarge,
                    fontWeight: FontWeight.w700,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  const AppText(
                    'Gunakan nomor NPL di bawah saat menekan Ikut Lelang.',
                    textAlign: TextAlign.center,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: AppSpacings.lg),
                  _Card(
                    child: Column(
                      children: [
                        _Row('Total Dibayar', CurrencyFormatter.rupiah(order.totalAmount), bold: true),
                        _Row('Metode Pembayaran', order.paymentMethodName),
                        if (paidAt != null) _Row('Waktu Pembayaran', '${_paidAt.format(paidAt)} WIB'),
                        _Row('No. Pesanan', order.orderId),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacings.lg),
                  AppText(
                    'Nomor NPL Anda (${order.npls.length})',
                    variant: AppTextVariant.titleSmall,
                    fontWeight: FontWeight.w700,
                  ),
                  const SizedBox(height: AppSpacings.sm),
                  for (final npl in order.npls) ...[
                    _Card(
                      child: Row(
                        children: [
                          AppImage(src: _productIcons[npl.productId], width: 28),
                          const SizedBox(width: AppSpacings.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText(npl.nplNumber, variant: AppTextVariant.titleSmall, fontWeight: FontWeight.w700),
                                AppText(
                                  '${npl.branchName} · ${_schedule.format(npl.scheduleStartAt)} WIB',
                                  variant: AppTextVariant.labelSmall,
                                  color: AppColors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Salin nomor NPL',
                            icon: const Icon(Icons.copy_rounded, size: 18, color: AppColors.neutral500),
                            onPressed: () async {
                              await Clipboard.setData(ClipboardData(text: npl.nplNumber));
                              AppToast.show('Nomor NPL disalin', type: AppToastType.success);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacings.sm),
                  ],
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacings.md, AppSpacings.sm, AppSpacings.md, AppSpacings.md),
                child: AppButton(
                  label: 'Kembali ke Beranda',
                  borderRadius: AppRadius.full,
                  onPressed: () => context.go(AppRoutes.dashboard),
                ),
              ),
            ),
          ],
        );
  }
}

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacings.md, vertical: AppSpacings.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: child,
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _Row(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: AppText(label, variant: AppTextVariant.bodySmall, color: AppColors.textSecondary)),
          const SizedBox(width: AppSpacings.sm),
          Flexible(
            child: AppText(
              value,
              textAlign: TextAlign.right,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
