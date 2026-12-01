import 'package:emas/core/constants/app_elevations.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/utils/app_form_utils.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/kyc/domain/entities/bank.dart';
import 'package:emas/features/kyc/presentation/bloc/bank_inquiry/bank_inquiry_cubit.dart';
import 'package:emas/features/kyc/presentation/kyc_navigation.dart';
import 'package:emas/features/kyc/presentation/state/kyc_draft_store.dart';
import 'package:emas/shared/widgets/loading/app_loading.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:emas/features/kyc/presentation/widgets/verification_stepper.dart';
import 'package:emas/core/utils/navigation_extension.dart';

class BankVerificationPage extends StatelessWidget {
  const BankVerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _BankVerificationContent();
  }
}

class _BankVerificationContent extends StatefulWidget {
  const _BankVerificationContent();

  @override
  State<_BankVerificationContent> createState() => _BankVerificationContentState();
}

class _BankVerificationContentState extends State<_BankVerificationContent> with AppFormMixin<_BankVerificationContent> {
  final _accountNameController = TextEditingController();
  final _accountNoController = TextEditingController();
  final _draft = getIt<KycDraftStore>();
  late final BankInquiryCubit _inquiryCubit = getIt<BankInquiryCubit>();

  Bank? _bank;

  @override
  void initState() {
    super.initState();
    // Dibuka lagi dari Review: tampilkan rekening yang sudah dicek.
    final saved = _draft.bank;
    if (saved != null) {
      _bank = Bank.byCode(saved.bankCode);
      _accountNoController.text = saved.accountNumber;
      _accountNameController.text = saved.accountHolder;
    }
  }

  @override
  void dispose() {
    _accountNameController.dispose();
    _accountNoController.dispose();
    _inquiryCubit.close();
    super.dispose();
  }

  /// Bank / nomor rekening berubah → nama pemilik lama tidak berlaku lagi.
  void _resetHolder() {
    if (_accountNameController.text.isNotEmpty) _accountNameController.clear();
  }

  Future<void> _onSubmit() async {
    if (!validateForm()) return;
    final nik = _draft.nik;
    if (nik == null) {
      await AppErrorDialog.show(context, message: 'Data KTP belum lengkap. Silakan ulangi verifikasi KTP.');
      return;
    }
    FocusScope.of(context).unfocus();
    await _inquiryCubit.check(
      nik: nik,
      bankCode: _bank!.code,
      bankAccount: _accountNoController.text.trim(),
    );
  }

  Future<void> _onInquiryState(BuildContext context, BankInquiryState state) async {
    switch (state) {
      case BankInquirySuccess(:final inquiry):
        _accountNameController.text = inquiry.accountHolder;
        _draft.bank = KycBankForm(
          bankCode: _bank!.code,
          bankName: _bank!.name,
          accountNumber: _accountNoController.text.trim(),
          inquiry: inquiry,
        );
        if (KycEditMode.isActive(context)) {
          context.pop();
        } else {
          await context.push(AppRoutes.confirmationVerification);
        }
      case BankInquiryFailure(:final message):
        await AppErrorDialog.show(context, message: message);
      case BankInquiryIdle():
      case BankInquiryChecking():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BankInquiryCubit, BankInquiryState>(
      bloc: _inquiryCubit,
      listener: _onInquiryState,
      builder: (context, state) => Stack(
        children: [
          _buildForm(context),
          // Loading layar penuh saat cek rekening, sama seperti login.
          if (state is BankInquiryChecking) const AppLoading(),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return AppScaffoldWrapper(
      backgroundColor: AppColors.white,
      appBar: AppPageBar(
        title: 'Verifikasi Akun',
        onBack: () => context.popOrGo(),
        elevation: AppElevations.xs,
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                const AppSpacer.md(),
                const VerificationStepper(currentStep: 2),
                Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: AppSpacings.md,
                    vertical: AppSpacings.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppText(
                        'Informasi Data Bank',
                        variant: AppTextVariant.titleMedium,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      const AppSpacer.xs(),
                      const AppText(
                        'Rekening digunakan untuk pengembalian dana deposit.',
                        variant: AppTextVariant.bodySmall,
                        color: AppColors.textLabel,
                      ),
                      const AppSpacer.md(),

                      AppDropdownField<Bank>(
                        label: 'Bank',
                        hint: 'Pilih nama bank',
                        value: _bank,
                        items: Bank.all,
                        itemLabel: (bank) => bank.name,
                        onChanged: (v) => setState(() {
                          _bank = v;
                          _resetHolder();
                        }),
                        validator: (v) => v == null ? 'Bank wajib dipilih' : null,
                      ),
                      const AppSpacer.md(),
                      AppTextField(
                        controller: _accountNoController,
                        label: 'Nomor Rekening',
                        hint: 'Masukkan nomor rekening',
                        keyboardType: TextInputType.number,
                        inputFormatters: AppInputFormatters.digitsOnly(),
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(_resetHolder),
                        validator: AppValidators.compose([
                          AppValidators.required(message: 'Nomor rekening wajib diisi'),
                          AppValidators.minLength(6, message: 'Nomor rekening minimal 6 digit'),
                        ]),
                      ),
                      const AppSpacer.md(),
                      // Diisi otomatis dari hasil cek rekening; tidak bisa diedit.
                      AppTextField(
                        controller: _accountNameController,
                        label: 'Atas Nama',
                        hint: 'Terisi otomatis setelah rekening dicek',
                        enabled: false,
                      ),

                      const AppSpacer.lg(),

                      AppButton(
                        label: 'Lanjut',
                        onPressed: _onSubmit,
                        borderRadius: 25,
                      ),
                      const AppSpacer.md(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
