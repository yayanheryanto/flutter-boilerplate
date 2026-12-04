import 'dart:async';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/kyc/domain/entities/kyc_submission.dart';
import 'package:emas/features/kyc/presentation/bloc/kyc_submit/kyc_submit_cubit.dart';
import 'package:emas/features/kyc/presentation/kyc_navigation.dart';
import 'package:emas/features/kyc/presentation/state/kyc_draft_store.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/buttons/app_button.dart';
import 'package:emas/shared/widgets/dialogs/app_dialog.dart';
import 'package:emas/shared/widgets/loading/app_loading.dart';
import 'package:emas/shared/widgets/display/app_spacer.dart';
import 'package:emas/shared/widgets/typography/app_text.dart';
import 'package:emas/features/kyc/presentation/widgets/verification_stepper.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
  final KycSubmitCubit _submitCubit = getIt<KycSubmitCubit>();

  @override
  void dispose() {
    _submitCubit.close();
    super.dispose();
  }

  /// Gabungkan isian semua form; `null` bila ada langkah yang belum lengkap.
  KycSubmission? _buildSubmission() {
    final identity = _draft.identity;
    final address = _draft.address;
    final bank = _draft.bank;
    final photoPath = _draft.ktpPhotoPath;
    if (identity == null || address == null || bank == null || photoPath == null) return null;

    return KycSubmission(
      ktpPhotoPath: photoPath,
      nik: identity.nik,
      name: identity.name,
      gender: identity.gender,
      birthPlace: identity.birthPlace,
      birthDate: identity.birthDate,
      occupation: identity.occupation,
      nationality: identity.nationality,
      address: address.address,
      rt: address.rt,
      rw: address.rw,
      province: address.province?.name,
      city: address.city?.name,
      district: address.district?.name,
      village: address.village?.name,
      provinceId: address.province?.id,
      cityId: address.city?.id,
      districtId: address.district?.id,
      villageId: address.village?.id,
      postalCode: address.postalCode,
      bankCode: bank.bankCode,
      bankName: bank.bankName,
      bankAccount: bank.accountNumber,
      bankAccountName: bank.accountHolder,
      bankInquiryTrxId: bank.inquiry?.transactionId,
    );
  }

  Future<void> _onVerify() async {
    if (!_agreedToTerms) return;
    final submission = _buildSubmission();
    if (submission == null) {
      await AppErrorDialog.show(
        context,
        message: 'Data verifikasi belum lengkap. Silakan lengkapi Verifikasi KTP, Informasi Pribadi, '
            'dan Informasi Data Bank.',
      );
      return;
    }
    await _submitCubit.submit(submission);
  }

  Future<void> _onSubmitState(BuildContext context, KycSubmitState state) async {
    switch (state) {
      case KycSubmitSuccess():
        _draft.clear();
        context.go(AppRoutes.accountProcessed);
      case KycSubmitFailure(:final message):
        await AppErrorDialog.show(context, message: message);
      case KycSubmitIdle():
      case KycSubmitInProgress():
        break;
    }
  }

  /// Buka form dalam mode ubah: data terakhir sudah terisi, dan tombol
  /// Lanjut kembali ke halaman ini.
  Future<void> _edit(String route) => context.push(KycEditMode.path(route));

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<KycSubmitCubit, KycSubmitState>(
      bloc: _submitCubit,
      listener: _onSubmitState,
      // Saat submit berjalan, tombol back (sistem & app bar) diblok: request
      // tidak dibatalkan karena server mungkin sudah memproses — tunggu hasilnya.
      builder: (context, state) => PopScope(
        canPop: state is! KycSubmitInProgress,
        child: Stack(
          children: [
            _buildPage(context),
            // Overlay juga menahan sentuhan, termasuk tombol back di app bar.
            if (state is KycSubmitInProgress) const AppLoading(),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(BuildContext context) {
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

                    _ReviewItem(
                      label: 'Verifikasi KTP',
                      onTap: () => unawaited(_edit(AppRoutes.idCardVerification)),
                    ),
                    const AppSpacer.sm(),
                    _ReviewItem(
                      label: 'Informasi Pribadi',
                      onTap: () => unawaited(_edit(AppRoutes.addressVerification)),
                    ),
                    const AppSpacer.sm(),
                    _ReviewItem(
                      label: 'Informasi Data Bank',
                      onTap: () => unawaited(_edit(AppRoutes.bankVerification)),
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

class _ReviewItem extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ReviewItem({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppSpacings.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacings.md),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacings.md,
            vertical: AppSpacings.md,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacings.md),
            border: Border.all(
              color: AppColors.border,
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              // Checkmark badge
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.primary500,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
              const AppSpacer.md(horizontal: true),

              // Label
              Expanded(
                child: AppText(
                  label,
                  fontWeight: FontWeight.w500,
                ),
              ),

              // Chevron
              Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
