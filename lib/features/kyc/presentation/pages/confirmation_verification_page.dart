import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/kyc/domain/entities/ktp_data.dart';
import 'package:emas/features/kyc/presentation/kyc_navigation.dart';
import 'package:emas/features/kyc/presentation/state/kyc_draft_store.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/buttons/app_button.dart';
import 'package:emas/shared/widgets/display/app_spacer.dart';
import 'package:emas/shared/widgets/typography/app_text.dart';
import 'package:emas/features/kyc/presentation/widgets/verification_stepper.dart';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:emas/core/utils/navigation_extension.dart';

class ConfirmationVerificationPage extends StatefulWidget {
  const ConfirmationVerificationPage({super.key});

  @override
  State<ConfirmationVerificationPage> createState() => _ConfirmationVerificationPageState();
}

class _ConfirmationVerificationPageState extends State<ConfirmationVerificationPage> {
  bool _agreedToTerms = false;
  final _draft = getIt<KycDraftStore>();
  final _dateFormat = DateFormat('d MMMM yyyy', 'id_ID');

  void _onVerify() {
    if (!_agreedToTerms) return;
    // TODO: kirim data verifikasi (_draft) ke API saat endpoint tersedia.
    _draft.clear();
    context.go(AppRoutes.accountProcessed);
  }

  /// Buka halaman form dalam mode ubah; setelah kembali, tampilkan data terbaru.
  Future<void> _edit(String route) async {
    await context.push(KycEditMode.path(route));
    if (mounted) setState(() {});
  }

  String _gender(KtpGender? g) => switch (g) {
        KtpGender.male => 'Laki-laki',
        KtpGender.female => 'Perempuan',
        null => '',
      };

  String _birth(KycIdentityForm i) {
    final date = i.birthDate == null ? '' : _dateFormat.format(i.birthDate!);
    return [i.birthPlace, date].where((e) => e.isNotEmpty).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final identity = _draft.identity;
    final address = _draft.address;
    final bank = _draft.bank;

    return AppScaffoldWrapper(
      backgroundColor: AppColors.white,
      appBar: AppPageBar(
        elevation: 1,
        title: 'Verifikasi Akun',
        onBack: () => context.popOrGo(),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppSpacer.md(),
            const VerificationStepper(currentStep: 3),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacings.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    const AppText(
                      'Cek kembali apakah data di bawah ini sudah benar?',
                      variant: AppTextVariant.titleMedium,
                      fontWeight: FontWeight.bold,
                    ),
                    const AppSpacer.lg(),

                    _ReviewSection(
                      title: 'Data KTP',
                      onEdit: () => _edit(AppRoutes.idCardVerification),
                      leading: _draft.ktpPhotoPath == null ? null : _KtpThumbnail(path: _draft.ktpPhotoPath!),
                      rows: [
                        ('NIK', identity?.nik),
                        ('Nama Lengkap', identity?.name),
                        ('Jenis Kelamin', _gender(identity?.gender)),
                        ('Tempat, Tanggal Lahir', identity == null ? null : _birth(identity)),
                        ('Pekerjaan', identity?.occupation),
                        ('Kewarganegaraan', identity?.nationality),
                      ],
                    ),
                    const AppSpacer.md(),
                    _ReviewSection(
                      title: 'Informasi Alamat',
                      onEdit: () => _edit(AppRoutes.addressVerification),
                      rows: [
                        ('Alamat', address?.address),
                        ('RT/RW', address == null ? null : '${address.rt}/${address.rw}'),
                        ('Provinsi', address?.province),
                        ('Kota/Kabupaten', address?.city),
                        ('Kecamatan', address?.district),
                        ('Kelurahan/Desa', address?.village),
                      ],
                    ),
                    const AppSpacer.md(),
                    _ReviewSection(
                      title: 'Informasi Data Bank',
                      onEdit: () => _edit(AppRoutes.bankVerification),
                      rows: [
                        ('Bank', bank?.bankName),
                        ('Nomor Rekening', bank?.accountNumber),
                        ('Atas Nama', bank?.accountHolder),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Bottom section ────────────────────────────────────────────
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.fromLTRB(
                AppSpacings.lg,
                AppSpacings.md,
                AppSpacings.lg,
                AppSpacings.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Checkbox(
                          value: _agreedToTerms,
                          onChanged: (v) => setState(() => _agreedToTerms = v ?? false),
                          activeColor: AppColors.primary500,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                            children: [
                              const TextSpan(text: 'Saya menyetujui '),
                              TextSpan(
                                text: 'syarat dan ketentuan lelang',
                                style: const TextStyle(
                                  color: AppColors.primary500,
                                  fontWeight: FontWeight.w600,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    // TODO: open terms page
                                  },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const AppSpacer.md(),

                  AppButton(
                    label: 'Verifikasi Akun',
                    onPressed: _agreedToTerms ? _onVerify : null,
                    borderRadius: 25,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu kategori data review: judul + tautan "Ubah", lalu baris label–nilai.
class _ReviewSection extends StatelessWidget {
  final String title;
  final VoidCallback onEdit;
  final List<(String, String?)> rows;
  final Widget? leading;

  const _ReviewSection({
    required this.title,
    required this.onEdit,
    required this.rows,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacings.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  title,
                  variant: AppTextVariant.titleSmall,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(6),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: AppText(
                    'Ubah',
                    variant: AppTextVariant.bodyMedium,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary500,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacings.lg, color: AppColors.border),
          if (leading != null) ...[leading!, const AppSpacer.md()],
          for (final (i, (label, value)) in rows.indexed) ...[
            if (i > 0) const AppSpacer.sm(),
            _ReviewRow(label: label, value: value),
          ],
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  final String label;
  final String? value;

  const _ReviewRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final v = value?.trim();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: AppText(label, variant: AppTextVariant.bodySmall, color: AppColors.textLabel),
        ),
        const AppSpacer.sm(horizontal: true),
        Expanded(
          flex: 3,
          child: AppText(
            v == null || v.isEmpty ? '-' : v,
            variant: AppTextVariant.bodyMedium,
            fontWeight: FontWeight.w500,
            color: AppColors.textDark,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

class _KtpThumbnail extends StatelessWidget {
  final String path;

  const _KtpThumbnail({required this.path});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: AspectRatio(
        aspectRatio: 85.6 / 54, // rasio kartu KTP
        child: Image.file(
          File(path),
          fit: BoxFit.cover,
          cacheWidth: 800,
          errorBuilder: (_, _, _) => const ColoredBox(
            color: AppColors.inputBackground,
            child: Center(child: Icon(Icons.badge_outlined, color: AppColors.textLabel)),
          ),
        ),
      ),
    );
  }
}
