import 'dart:async';

import 'package:emas/core/constants/app_radius.dart';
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
            ProfileLoading() => const Center(child: CircularProgressIndicator()),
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
          // TODO: navigasi ke halaman ubah profil
          onAction: info == null ? null : () {},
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
          // TODO: navigasi ke halaman ubah alamat
          onAction: address == null ? null : () {},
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
        ],

        const AppSpacer.lg(),
        const Divider(height: 1, color: AppColors.neutral200),
        const AppSpacer.lg(),

        _SectionHeader(
          title: 'Informasi Data Bank',
          actionLabel: 'Ubah Data Bank',
          // TODO: navigasi ke halaman ubah data bank
          onAction: bank == null ? null : () {},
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

  @override
  Widget build(BuildContext context) {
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
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: SizedBox(
                  width: 200,
                  height: 120,
                  child: photoUrl == null
                      ? Image.asset(Images.placeholderIdCard, fit: BoxFit.cover)
                      : Image.network(
                          photoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Image.asset(Images.placeholderIdCard, fit: BoxFit.cover),
                        ),
                ),
              ),
              const AppSpacer.md(),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      // TODO: buka preview foto KTP
                    },
                    icon: const Icon(
                      Icons.search_off_outlined,
                      size: 16,
                      color: AppColors.blue200,
                    ),
                    label: const AppText(
                      'Lihat Foto',
                      variant: AppTextVariant.labelMedium,
                      color: AppColors.blue200,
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
