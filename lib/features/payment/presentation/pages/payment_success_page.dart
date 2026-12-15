import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/constants/app_animations.dart';
import 'package:emas/core/constants/app_elevations.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/constants/images.dart';
import 'package:emas/features/payment/domain/entities/payment.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Halaman "pembayaran berhasil" bersama untuk semua jenis tagihan. Dibuka dari
/// Cara Pembayaran setelah tagihan `paid` dengan `?type={reference.type}`;
/// judul, pesan & tombol mengikuti jenisnya ([_SuccessContent.of]).
///
/// Tanpa request. Tombol back (app bar & HP) → Beranda.
class PaymentSuccessPage extends StatelessWidget {
  final PaymentReferenceType type;

  const PaymentSuccessPage({super.key, required this.type});

  /// Route halaman ini untuk satu jenis tagihan.
  static String routeFor(PaymentReferenceType type) =>
      Uri(path: AppRoutes.paymentSuccess, queryParameters: {'type': type.apiValue}).toString();

  @override
  Widget build(BuildContext context) {
    final content = _SuccessContent.of(type);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.dashboard);
      },
      child: AppScaffoldWrapper(
        backgroundColor: AppColors.white,
        appBar: AppPageBar(
          title: content.appBarTitle,
          elevation: AppElevations.xs,
          onBack: () => context.go(AppRoutes.dashboard),
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacings.md),
            child: Column(
              children: [
                const Spacer(),
                Lottie.asset(
                  AppAnimations.success,
                  width: 180,
                  height: 180,
                  // Gagal dimuat → frame diamnya (PNG), lalu ikon centang.
                  errorBuilder: (_, _, _) => AppImage(
                    src: Images.success,
                    width: 180,
                    height: 180,
                    fit: BoxFit.contain,
                    errorWidget: const Icon(
                      Icons.check_circle_rounded,
                      size: 120,
                      color: AppColors.success500,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacings.md),
                AppText(
                  content.title,
                  variant: AppTextVariant.titleLarge,
                  fontWeight: FontWeight.w700,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacings.xs),
                AppText(content.message, textAlign: TextAlign.center, color: AppColors.textSecondary),
                const Spacer(),
                AppButton(
                  label: content.buttonLabel,
                  borderRadius: AppRadius.full,
                  onPressed: () => context.go(content.buttonRoute),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Teks & tujuan tombol per jenis tagihan. Jenis tagihan baru cukup ditambah
/// satu `case` di sini.
class _SuccessContent {
  final String appBarTitle;
  final String title;
  final String message;
  final String buttonLabel;
  final String buttonRoute;

  const _SuccessContent({
    required this.appBarTitle,
    required this.title,
    required this.message,
    required this.buttonLabel,
    required this.buttonRoute,
  });

  factory _SuccessContent.of(PaymentReferenceType type) => switch (type) {
        PaymentReferenceType.nplOrder => _SuccessContent(
            appBarTitle: 'Beli NPL',
            title: 'Pembelian NPL Berhasil',
            message: 'Nomor NPL Anda sudah terbit dan bisa dilihat di menu NPL Aktif. '
                'Gunakan nomor tersebut saat menekan Ikut Lelang.',
            buttonLabel: 'Lihat NPL Aktif',
            buttonRoute:
                Uri(path: AppRoutes.dashboard, queryParameters: {'tab': 'npl', 'npl_tab': 'active'}).toString(),
          ),
        PaymentReferenceType.auctionSettlement => _SuccessContent(
            appBarTitle: 'Pelunasan',
            title: 'Pelunasan Berhasil',
            message: 'Pembayaran pelunasan lelang sudah kami terima. Detailnya bisa dilihat di menu Transaksi.',
            buttonLabel: 'Lihat Transaksi',
            buttonRoute: Uri(path: AppRoutes.dashboard, queryParameters: {'tab': 'transaction'}).toString(),
          ),
        PaymentReferenceType.unknown => const _SuccessContent(
            appBarTitle: 'Pembayaran',
            title: 'Pembayaran Berhasil',
            message: 'Pembayaran Anda sudah kami terima.',
            buttonLabel: 'Kembali ke Beranda',
            buttonRoute: AppRoutes.dashboard,
          ),
      };
}
