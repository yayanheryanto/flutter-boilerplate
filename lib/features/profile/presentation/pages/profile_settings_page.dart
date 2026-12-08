import 'dart:async';

import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:emas/core/constants/images.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';
import 'package:emas/features/profile/presentation/bloc/profile/profile_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProfileSettingsPage extends StatelessWidget {
  const ProfileSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileCubit>(
      create: (_) {
        final cubit = getIt<ProfileCubit>();
        unawaited(cubit.load());
        return cubit;
      },
      child: AppScaffoldWrapper(
        backgroundColor: AppColors.white,
        appBar: const AppPageBar(title: 'Pengaturan Profil'),
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) => switch (state) {
            ProfileLoading() => const _ProfileSkeleton(),
            ProfileFailure(:final message) => ErrorStateWidget(
                message: message,
                onRetry: () => unawaited(context.read<ProfileCubit>().load()),
              ),
            ProfileLoaded(:final profile) => RefreshIndicator(
                onRefresh: () => context.read<ProfileCubit>().load(),
                child: _ProfileContent(profile: profile),
              ),
          },
        ),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final UserProfile profile;

  const _ProfileContent({required this.profile});

  /// Buka form KYC dalam mode ubah, terisi data [profile] saat ini.
  // TODO(api): setelah penyimpanan tersedia, muat ulang profil saat kembali.
  void _openEdit(BuildContext context, String route) {
    unawaited(context.push(route, extra: profile));
  }

  @override
  Widget build(BuildContext context) {
    final account = profile.account;
    final info = profile.profile;
    final address = profile.address;
    final bank = profile.bank;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacings.md),
      children: [
        _SectionHeader(
          title: 'Informasi Akun',
          actionLabel: 'Ubah Akun',
          // TODO: navigasi ke halaman ubah akun
          onAction: () {},
        ),
        const AppSpacer.md(),
        _FieldRow(label: 'Email', value: account.email),
        const AppSpacer.md(),
        _FieldRow(label: 'Nomor Telepon', value: account.phoneNumber),

        const AppSpacer.lg(),
        const Divider(height: 1, color: AppColors.neutral200),
        const AppSpacer.lg(),

        _SectionHeader(
          title: 'Informasi Profil',
          actionLabel: 'Ubah Profil',
          // Form KYC mode ubah (NIK & foto KTP terkunci).
          onAction: info == null ? null : () => _openEdit(context, AppRoutes.idCardVerification),
        ),
        const AppSpacer.md(),
        if (info == null)
          const _NotVerifiedNote()
        else ...[
          _FieldRow(label: 'Mendaftar Lelang Sebagai', value: info.registeredAs),
          const AppSpacer.md(),
          _KtpPhotoField(photoUrl: info.ktpPhotoUrl),
          const AppSpacer.md(),
          _FieldRow(label: 'NIK KTP', value: info.nik),
          const AppSpacer.md(),
          _FieldRow(label: 'Nama Lengkap Sesuai KTP', value: info.fullName),
          const AppSpacer.md(),
          _FieldRow(label: 'Jenis Kelamin', value: info.gender),
          const AppSpacer.md(),
          _FieldRow(label: 'Tempat Lahir', value: info.birthPlace),
          const AppSpacer.md(),
          _FieldRow(label: 'Tanggal Lahir', value: info.birthDate),
          const AppSpacer.md(),
          _FieldRow(label: 'Pekerjaan', value: info.occupation),
          const AppSpacer.md(),
          _FieldRow(label: 'Kewarganegaraan', value: info.nationality),
        ],

        const AppSpacer.lg(),
        const Divider(height: 1, color: AppColors.neutral200),
        const AppSpacer.lg(),

        _SectionHeader(
          title: 'Informasi Alamat',
          actionLabel: 'Ubah Alamat',
          onAction: address == null ? null : () => _openEdit(context, AppRoutes.addressVerification),
        ),
        const AppSpacer.md(),
        if (address == null)
          const _NotVerifiedNote()
        else ...[
          _FieldRow(label: 'Alamat', value: address.address),
          const AppSpacer.md(),
          Row(
            children: [
              Expanded(child: _FieldRow(label: 'RT', value: address.rt)),
              const AppSpacer.md(horizontal: true),
              Expanded(child: _FieldRow(label: 'RW', value: address.rw)),
            ],
          ),
          const AppSpacer.md(),
          _FieldRow(label: 'Provinsi', value: address.province),
          const AppSpacer.md(),
          _FieldRow(label: 'Kota', value: address.city),
          const AppSpacer.md(),
          _FieldRow(label: 'Kecamatan', value: address.district),
          const AppSpacer.md(),
          _FieldRow(label: 'Kelurahan', value: address.subDistrict),
          const AppSpacer.md(),
          _FieldRow(label: 'Kode Pos', value: address.postalCode),
        ],

        const AppSpacer.lg(),
        const Divider(height: 1, color: AppColors.neutral200),
        const AppSpacer.lg(),

        _SectionHeader(
          title: 'Informasi Data Bank',
          actionLabel: 'Ubah Data Bank',
          onAction: bank == null ? null : () => _openEdit(context, AppRoutes.bankVerification),
        ),
        const AppSpacer.md(),
        if (bank == null)
          const _NotVerifiedNote()
        else ...[
          _FieldRow(label: 'Bank', value: bank.bankName),
          const AppSpacer.md(),
          _FieldRow(label: 'Nomor Rekening', value: bank.accountNumber),
          const AppSpacer.md(),
          _FieldRow(label: 'Atas Nama', value: bank.accountHolderName),
        ],
      ],
    );
  }
}

/// Skeleton dengan urutan, jarak, dan tinggi baris yang sama dengan
/// [_ProfileContent], agar konten tidak "melompat" saat data tampil.
class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacings.md),
      children: const [
        // Informasi Akun
        _SectionHeaderSkeleton(titleWidth: 0.55),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.12, valueWidth: 0.55),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.28, valueWidth: 0.4),
        _SectionDividerSkeleton(),

        // Informasi Profil
        _SectionHeaderSkeleton(titleWidth: 0.6),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.42, valueWidth: 0.3),
        AppSpacer.md(),
        _KtpPhotoSkeleton(),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.18, valueWidth: 0.45),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.4, valueWidth: 0.5),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.25, valueWidth: 0.25),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.22, valueWidth: 0.3),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.24, valueWidth: 0.35),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.2, valueWidth: 0.4),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.3, valueWidth: 0.15),
        _SectionDividerSkeleton(),

        // Informasi Alamat
        _SectionHeaderSkeleton(titleWidth: 0.62),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.14, valueWidth: 0.85),
        AppSpacer.md(),
        Row(
          children: [
            Expanded(child: _FieldRowSkeleton(labelWidth: 0.15, valueWidth: 0.25)),
            AppSpacer.md(horizontal: true),
            Expanded(child: _FieldRowSkeleton(labelWidth: 0.15, valueWidth: 0.25)),
          ],
        ),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.18, valueWidth: 0.4),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.12, valueWidth: 0.35),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.22, valueWidth: 0.3),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.2, valueWidth: 0.3),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.18, valueWidth: 0.15),
        _SectionDividerSkeleton(),

        // Informasi Data Bank
        _SectionHeaderSkeleton(titleWidth: 0.7),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.1, valueWidth: 0.2),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.3, valueWidth: 0.35),
        AppSpacer.md(),
        _FieldRowSkeleton(labelWidth: 0.2, valueWidth: 0.45),
      ],
    );
  }
}

/// Judul bagian (kiri) + tombol "Ubah …" berbentuk pil (kanan).
class _SectionHeaderSkeleton extends StatelessWidget {
  /// Lebar judul relatif terhadap ruang di kiri tombol.
  final double titleWidth;

  const _SectionHeaderSkeleton({required this.titleWidth});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: SkeletonLines(widthFactors: [titleWidth])),
        const SkeletonBox(width: 120, height: 36, borderRadius: AppRadius.full),
      ],
    );
  }
}

/// Label kecil di atas nilai tebal, seperti [_FieldRow].
class _FieldRowSkeleton extends StatelessWidget {
  final double labelWidth;
  final double valueWidth;

  const _FieldRowSkeleton({required this.labelWidth, required this.valueWidth});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonLines(widthFactors: [labelWidth], fontSize: 11),
        const AppSpacer.xxs(),
        SkeletonLines(widthFactors: [valueWidth]),
      ],
    );
  }
}

/// Label "Foto KTP" + kotak berbingkai berisi gambar 200×120, seperti [_KtpPhotoField].
class _KtpPhotoSkeleton extends StatelessWidget {
  const _KtpPhotoSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SkeletonLines(widthFactors: [0.16], fontSize: 11),
        const AppSpacer.sm(),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacings.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.neutral200),
          ),
          child: const Row(
            children: [
              SkeletonBox(width: 200, height: 120),
              Spacer(),
              SkeletonBox(width: 72, height: 14),
              AppSpacer.sm(horizontal: true),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionDividerSkeleton extends StatelessWidget {
  const _SectionDividerSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacings.lg),
      child: Divider(height: 1, color: AppColors.neutral200),
    );
  }
}

/// Pengganti isi bagian profil/alamat/bank bila akun belum verifikasi.
class _NotVerifiedNote extends StatelessWidget {
  const _NotVerifiedNote();

  @override
  Widget build(BuildContext context) {
    return const AppText(
      'Belum ada data. Lengkapi verifikasi akun terlebih dahulu.',
      variant: AppTextVariant.bodySmall,
      color: AppColors.textLabel,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;

  /// `null` = tombol nonaktif (mis. data belum ada).
  final VoidCallback? onAction;

  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: AppText(title, fontWeight: FontWeight.w700),
        ),
        SizedBox(
          child: AppButton(
            label: actionLabel,
            size: AppButtonSize.small,
            isExpanded: false,
            borderRadius: AppRadius.full,
            prefixIcon: Icons.edit_outlined,
            onPressed: onAction,
          ),
        ),
      ],
    );
  }
}

class _FieldRow extends StatelessWidget {
  final String label;
  final String value;

  const _FieldRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          label,
          variant: AppTextVariant.labelSmall,
          color: AppColors.textPrimary,
        ),
        const AppSpacer.xxs(),
        AppText(value.trim().isEmpty ? '-' : value, fontWeight: FontWeight.w700),
      ],
    );
  }
}

class _KtpPhotoField extends StatelessWidget {
  final String? photoUrl;

  const _KtpPhotoField({this.photoUrl});

  /// Buka foto KTP layar penuh (bisa di-zoom). Tanpa foto → tidak bisa dibuka.
  VoidCallback? _viewPhoto(BuildContext context) {
    final url = photoUrl;
    if (url == null || url.isEmpty) return null;
    return () => unawaited(AppPhotoViewer.show(context, src: url, title: 'Foto KTP'));
  }

  @override
  Widget build(BuildContext context) {
    final onView = _viewPhoto(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppText(
          'Foto KTP',
          variant: AppTextVariant.labelSmall,
          color: AppColors.textPrimary,
        ),
        const AppSpacer.sm(),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacings.sm),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.neutral200),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: onView,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: SizedBox(
                    width: 200,
                    height: 120,
                    child: AppImage(
                      src: photoUrl ?? Images.placeholderIdCard,
                      width: 200,
                      height: 120,
                      errorWidget: AppImage(src: Images.placeholderIdCard, width: 200, height: 120),
                    ),
                  ),
                ),
              ),
              const AppSpacer.md(),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onView,
                    icon: Icon(
                      Icons.zoom_in_rounded,
                      size: 16,
                      color: onView == null ? AppColors.neutral400 : AppColors.blue200,
                    ),
                    label: AppText(
                      'Lihat Foto',
                      variant: AppTextVariant.labelMedium,
                      color: onView == null ? AppColors.neutral400 : AppColors.blue200,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
