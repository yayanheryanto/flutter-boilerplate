import 'dart:async';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/utils/currency_formatter.dart';
import 'package:emas/features/npl/domain/entities/npl_cart_item.dart';
import 'package:emas/features/payment/domain/entities/payment_method.dart';
import 'package:emas/features/npl/presentation/bloc/buy_npl_confirmation/buy_npl_confirmation_cubit.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/bottomsheets/app_bottom_sheet.dart';
import 'package:emas/shared/widgets/buttons/app_button.dart';
import 'package:emas/shared/widgets/display/app_divider.dart';
import 'package:emas/shared/widgets/typography/app_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:emas/shared/widgets/display/app_image.dart';
import 'package:emas/shared/widgets/toast/app_toast.dart';
import 'package:emas/shared/widgets/skeleton/skeleton_atoms.dart';
import 'package:emas/shared/widgets/skeleton/skeleton_molecules.dart';

/// Pembayaran NPL: Total Tagihan, pilih metode pembayaran (popup dari
/// `GET /payment-methods`), setujui S&K, lalu Bayar (`POST /npl/orders`,
/// pesanan `pending` + tagihan VA) → halaman Cara Pembayaran. Setelah tagihan
/// dibayar, halaman itu lanjut ke Pembelian NPL Berhasil.
class BuyNplConfirmationPage extends StatelessWidget {
  final List<NplCartItem> items;

  const BuyNplConfirmationPage({super.key, required this.items});

  int get _totalAmount => items.fold(0, (sum, i) => sum + i.subtotal);

  Future<void> _showPaymentMethodSheet(BuildContext context) async {
    final cubit = context.read<BuyNplConfirmationCubit>();
    if (cubit.state.methodsStatus == MethodsStatus.failure) unawaited(cubit.loadMethods());
    await AppCustomBottomSheet.show<void>(
      context,
      title: 'Metode Pembayaran',
      contentPadding: const EdgeInsets.only(top: AppSpacings.sm),
      content: BlocProvider.value(
        value: cubit,
        child: BlocBuilder<BuyNplConfirmationCubit, BuyNplConfirmationState>(
          builder: (sheetContext, state) => switch (state.methodsStatus) {
            MethodsStatus.loading => Padding(
                padding: const EdgeInsets.all(AppSpacings.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 6; i++)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            SkeletonBox(width: 36, height: 24, borderRadius: 4),
                            SizedBox(width: AppSpacings.md),
                            Expanded(child: SkeletonLines(widthFactors: [0.6])),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            MethodsStatus.failure => Padding(
                padding: const EdgeInsets.all(AppSpacings.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppText('Gagal memuat metode pembayaran', color: AppColors.textSecondary),
                    TextButton(
                      onPressed: () => unawaited(cubit.loadMethods()),
                      child: const AppText('Coba lagi', color: AppColors.info500),
                    ),
                  ],
                ),
              ),
            MethodsStatus.loaded => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final method in state.methods)
                    _PaymentMethodTile(
                      method: method,
                      selected: state.selectedMethod?.id == method.id,
                      onTap: () {
                        cubit.selectPaymentMethod(method);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                ],
              ),
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BuyNplConfirmationCubit>(
      create: (_) {
        final cubit = getIt<BuyNplConfirmationCubit>();
        unawaited(cubit.loadMethods());
        return cubit;
      },
      child: BlocConsumer<BuyNplConfirmationCubit, BuyNplConfirmationState>(
        listenWhen: (prev, curr) => prev.order != curr.order || prev.errorId != curr.errorId,
        listener: (context, state) {
          final order = state.order;
          if (order != null) {
            // Ganti alur beli dengan Cara Pembayaran (back tidak membuat pesanan ganda).
            final next = Uri(path: AppRoutes.buyNplSuccess, queryParameters: {'order_id': order.orderId});
            context.go(
              Uri(
                path: AppRoutes.paymentGuide,
                queryParameters: {'payment_id': order.paymentId, 'next': next.toString()},
              ).toString(),
            );
          } else if (state.errorMessage != null) {
            AppToast.show(state.errorMessage!, type: AppToastType.error);
          }
        },
        builder: (context, state) {
          return AppScaffoldWrapper(
            backgroundColor: AppColors.white,
            appBar: const AppPageBar(title: 'Beli NPL'),
            body: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacings.md),
                    children: [
                      const _SectionTitle('Ringkasan Pembelian'),
                      const SizedBox(height: AppSpacings.sm),
                      _InfoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AppText(
                              'Total Tagihan',
                              variant: AppTextVariant.labelSmall,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(height: 4),
                            AppText(
                              CurrencyFormatter.rupiah(_totalAmount),
                              variant: AppTextVariant.titleMedium,
                              fontWeight: FontWeight.w700,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacings.lg),
                      const _SectionTitle('Metode Pembayaran'),
                      const SizedBox(height: AppSpacings.sm),
                      _PaymentMethodSelector(
                        selected: state.selectedMethod,
                        onTap: state.isPaying ? () {} : () => unawaited(_showPaymentMethodSheet(context)),
                      ),
                    ],
                  ),
                ),
                _BottomSection(
                  agreeToTerms: state.agreeToTerms,
                  canPay: state.canPay,
                  isPaying: state.isPaying,
                  onAgreeChanged: (value) =>
                      context.read<BuyNplConfirmationCubit>().setAgreeToTerms(value ?? false),
                  onPay: state.canPay ? () => unawaited(context.read<BuyNplConfirmationCubit>().pay(items)) : null,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return AppText(
      text,
      variant: AppTextVariant.titleMedium,
      fontWeight: FontWeight.w700,
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Widget child;

  const _InfoCard({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(
        AppSpacings.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(
          AppRadius.lg,
        ),
        border: Border.all(
          color: AppColors.neutral200,
        ),
      ),
      child: child,
    );
  }
}

class _PaymentMethodSelector extends StatelessWidget {
  final PaymentMethod? selected;
  final VoidCallback onTap;

  const _PaymentMethodSelector({
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacings.md,
          vertical: AppSpacings.sm + 6,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(
            AppRadius.lg,
          ),
          border: Border.all(
            color: selected != null ? AppColors.primary500 : AppColors.neutral300,
          ),
        ),
        child: Row(
          children: [
            if (selected != null) ...[
              _BankLogo(
                logoAsset: selected!.logoAsset,
              ),
              const SizedBox(
                width: AppSpacings.sm,
              ),
            ],
            Expanded(
              child: AppText(
                selected?.name ?? 'Pilih metode pembayaran',
                color: selected != null ? AppColors.textPrimary : AppColors.neutral400,
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.neutral400,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacings.lg,
              vertical: AppSpacings.md,
            ),
            child: Row(
              children: [
                _BankLogo(
                  logoAsset: method.logoAsset,
                ),
                const SizedBox(
                  width: AppSpacings.md,
                ),
                Expanded(
                  child: AppText(
                    method.name,
                    variant: AppTextVariant.labelMedium,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? AppColors.primary500 : AppColors.textPrimary,
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.primary500,
                    size: 22,
                  ),
              ],
            ),
          ),
        ),
        const AppDivider(
          height: 1,
        ),
      ],
    );
  }
}

class _BankLogo extends StatelessWidget {
  final String logoAsset;

  const _BankLogo({
    required this.logoAsset,
  });

  final double size = 36;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: AppImage(
        src: logoAsset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorWidget: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.neutral100,
            borderRadius: BorderRadius.circular(
              AppRadius.xs,
            ),
          ),
          child: const Icon(
            Icons.account_balance_rounded,
            size: 20,
            color: AppColors.neutral400,
          ),
        ),
      ),
    );
  }
}

class _BottomSection extends StatelessWidget {
  final bool agreeToTerms;
  final bool canPay;
  final bool isPaying;
  final ValueChanged<bool?> onAgreeChanged;
  final VoidCallback? onPay;

  const _BottomSection({
    required this.agreeToTerms,
    required this.canPay,
    required this.isPaying,
    required this.onAgreeChanged,
    required this.onPay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.fromLTRB(
        AppSpacings.md,
        AppSpacings.sm,
        AppSpacings.md,
        AppSpacings.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: agreeToTerms,
                  onChanged: onAgreeChanged,
                  activeColor: AppColors.primary500,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  side: const BorderSide(
                    color: AppColors.neutral300,
                  ),
                ),
              ),
              const SizedBox(
                width: AppSpacings.sm,
              ),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                    children: [
                      const TextSpan(
                        text: 'Saya menyetujui ',
                      ),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: GestureDetector(
                          onTap: () {
                            // TODO:
                            // Buka halaman syarat & ketentuan.
                          },
                          child: const Text(
                            'Syarat dan Ketentuan EMAS',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.turquoise400,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(
            height: AppSpacings.md,
          ),

          // ─────────────────────────────────────────────────────────────────
          // Bayar Button
          // ─────────────────────────────────────────────────────────────────

          AppButton(
            label: 'Bayar',
            borderRadius: AppRadius.full,
            isLoading: isPaying,
            onPressed: onPay,
          ),
        ],
      ),
    );
  }
}
