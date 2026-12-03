import 'dart:async';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/images.dart';
import 'package:emas/features/auction/domain/entities/auction_item.dart';
import 'package:emas/shared/widgets/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:emas/features/dashboard/presentation/bloc/dashboard/dashboard_cubit.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';
import 'package:go_router/go_router.dart';

final Map<AuctionCategory, String> _categoryIcons = {
  AuctionCategory.mobil: Images.carIcon,
  AuctionCategory.motor: Images.motorcycleIcon,
  AuctionCategory.elektronik: Images.electronicIcon,
};

const List<AuctionCategory> _categories = [
  AuctionCategory.mobil,
  AuctionCategory.motor,
  AuctionCategory.elektronik,
];

class CategorySection extends StatelessWidget {
  const CategorySection({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 82,
      width: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _categories
            .map(
              (category) => _CategoryItem(
                category: category,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final AuctionCategory category;

  const _CategoryItem({
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    final String icon = _categoryIcons[category]!;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        if (!await _ensureCanUseAuction(context)) return;
        if (!context.mounted) return;

        // Kategori Elektronik belum tersedia → halaman informasi.
        if (category == AuctionCategory.elektronik) {
          await context.push(AppRoutes.featureUnavailablePath(title: category.label));
          return;
        }
        await context.push(AppRoutes.auctionList);
      },
      child: SizedBox(
        width: 82,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ============================================================
            // CATEGORY ICON
            // ============================================================
            SizedBox(
              width: 56,
              height: 46,
              child: FittedBox(
                child: AppImage(
                  src: icon,
                ),
              ),
            ),

            const AppSpacer.xs(),

            // ============================================================
            // CATEGORY LABEL
            // ============================================================
            AppText(
              category.label,
              variant: AppTextVariant.bodySmall,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}

/// Syarat memakai menu lelang (Mobil / Motor / Elektronik), dari status akun
/// di [DashboardCubit] (`GET /profile`):
/// 1. akun dibekukan → popup akun dibekukan (sama seperti login);
/// 2. belum verifikasi (`unverified` / `rejected`) → popup ajakan verifikasi
///    dengan tombol Tutup & Verifikasi;
/// 3. verifikasi sedang diproses (`pending`) → popup informasi;
/// 4. status belum termuat → muat ulang & minta coba lagi.
///
/// `true` bila boleh lanjut.
Future<bool> _ensureCanUseAuction(BuildContext context) async {
  final cubit = context.read<DashboardCubit>();
  final state = cubit.state;

  if (state.accountStatus == AccountStatus.suspended) {
    await AppErrorDialog.show(
      context,
      message: 'Akun anda dibekukan, silahkan hubungi kantor Mega Finance terdekat',
    );
    return false;
  }

  switch (state.kycStatus) {
    case KycStatus.verified:
      return true;
    case KycStatus.unverified:
    case KycStatus.rejected:
      final verify = await AppConfirmDialog.show(
        context,
        title: 'Verifikasi Akun',
        message: 'Anda tidak bisa menggunakan fitur ini, silahkan melakukan verifikasi terlebih dahulu',
        confirmLabel: 'Verifikasi',
        cancelLabel: 'Tutup',
        type: AppDialogType.warning,
      );
      if (verify == true && context.mounted) await context.push(AppRoutes.idCardGuide);
      return false;
    case KycStatus.pending:
      await AppAlertDialog.show(
        context,
        title: 'Verifikasi Diproses',
        message: 'Verifikasi akun Anda sedang diproses. Fitur ini bisa digunakan setelah verifikasi disetujui.',
        buttonLabel: 'Tutup',
        type: AppDialogType.info,
      );
      return false;
    case null:
      unawaited(cubit.loadAccountStatus());
      await AppErrorDialog.show(
        context,
        message: 'Status akun belum termuat. Silakan coba lagi beberapa saat.',
      );
      return false;
  }
}
