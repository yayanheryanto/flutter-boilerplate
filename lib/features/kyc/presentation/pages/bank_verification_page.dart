import 'dart:async';

import 'package:emas/core/constants/app_elevations.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/utils/app_form_utils.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/firebase/remote_config_service.dart';
import 'package:emas/features/kyc/domain/entities/bank.dart';
import 'package:emas/features/kyc/domain/entities/bank_account_inquiry.dart';
import 'package:emas/features/kyc/presentation/bloc/bank_inquiry/bank_inquiry_cubit.dart';
import 'package:emas/features/kyc/presentation/bloc/bank_list/bank_list_cubit.dart';
import 'package:emas/features/kyc/presentation/kyc_navigation.dart';
import 'package:emas/features/kyc/presentation/profile_edit_save.dart';
import 'package:emas/features/kyc/presentation/state/kyc_draft_store.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';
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
  /// Diisi bila dibuka dari "Ubah Data Bank" (lihat [KycProfileEdit]).
  final UserProfile? editProfile;

  const BankVerificationPage({super.key, this.editProfile});

  @override
  Widget build(BuildContext context) {
    return _BankVerificationContent(editProfile: editProfile);
  }
}

class _BankVerificationContent extends StatefulWidget {
  final UserProfile? editProfile;

  const _BankVerificationContent({this.editProfile});

  @override
  State<_BankVerificationContent> createState() => _BankVerificationContentState();
}

class _BankVerificationContentState extends State<_BankVerificationContent>
    with AppFormMixin<_BankVerificationContent>, ProfileEditSave<_BankVerificationContent> {
  final _accountNameController = TextEditingController();
  final _accountNoController = TextEditingController();
  final _draft = getIt<KycDraftStore>();
  late final BankInquiryCubit _inquiryCubit = getIt<BankInquiryCubit>();
  final BankListCubit _bankListCubit = getIt<BankListCubit>();

  Bank? _bank;

  /// Hasil "Cek Rekening" terakhir; null = belum dicek / data berubah.
  BankAccountInquiry? _inquiry;

  /// Atas Nama baru diwajibkan saat Lanjut, bukan saat Cek Rekening.
  bool _requireHolder = false;

  bool get _isProfileEdit => widget.editProfile != null;

  /// Ubah Data Bank: rekening tersimpan dianggap sudah dicek sampai bank
  /// atau nomor rekening diubah.
  bool _holderFromProfile = false;

  /// Bank dari profil; dicocokkan ke daftar bank setelah daftar dimuat.
  BankInfo? _profileBank;

  @override
  void initState() {
    super.initState();
    unawaited(_bankListCubit.load());
    final profileBank = widget.editProfile?.bank;
    if (profileBank != null) {
      _profileBank = profileBank;
      _accountNoController.text = profileBank.accountNumber;
      _accountNameController.text = profileBank.accountHolderName;
      _holderFromProfile = true;
      return;
    }
    // Dibuka lagi dari Review: tampilkan rekening yang sudah dicek.
    final saved = _draft.bank;
    if (saved != null) {
      _bank = saved.bank;
      _accountNoController.text = saved.accountNumber;
      _accountNameController.text = saved.accountHolder;
      _inquiry = saved.inquiry;
    }
  }

  @override
  void dispose() {
    _accountNameController.dispose();
    _accountNoController.dispose();
    unawaited(_inquiryCubit.close());
    unawaited(_bankListCubit.close());
    super.dispose();
  }

  /// Wajib cek rekening (Remote Config, sama untuk semua bank). Dibaca sekali
  /// saat halaman dibuka.
  final bool _requiresCheck = getIt<RemoteConfigService>().isRequiredCheckAccountNo;

  /// Bank / nomor rekening berubah → hasil cek rekening tidak berlaku lagi.
  /// Nama pemilik ikut dikosongkan bila berasal dari cek rekening; nama yang
  /// diisi manual dipertahankan saat nomor rekening diubah.
  void _resetHolder({bool keepManualName = false}) {
    _inquiry = null;
    _holderFromProfile = false;
    if (keepManualName && !_requiresCheck) return;
    if (_accountNameController.text.isNotEmpty) _accountNameController.clear();
  }

  /// Pilih bank profil di dropdown setelah daftar bank dimuat (cocok lewat
  /// id bank, atau nama bila id tidak ada).
  void _onBankListState(BuildContext context, BankListState state) {
    final profileBank = _profileBank;
    if (profileBank == null || state is! BankListLoaded) return;
    _profileBank = null;
    // Id dulu; nama sebagai cadangan (id bisa tersaring sebagai duplikat nama).
    final name = profileBank.bankName.trim().toUpperCase();
    final match = state.banks.where((b) => profileBank.bankId.isNotEmpty && b.id == profileBank.bankId).followedBy(
          state.banks.where((b) => b.name.trim().toUpperCase() == name),
        );
    if (match.isNotEmpty) setState(() => _bank = match.first);
  }

  /// Tombol "Cek Rekening" di suffix Nomor Rekening.
  Future<void> _onCheckAccount() async {
    _requireHolder = false;
    if (!validateForm()) return;
    final nik = widget.editProfile?.profile?.nik ?? _draft.nik;
    if (nik == null || nik.isEmpty) {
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

  Future<void> _onSubmit() async {
    _requireHolder = true;
    if (!validateForm()) return;
    final inquiry = _requiresCheck ? _inquiry : null;
    if (_requiresCheck && inquiry == null && !_holderFromProfile) {
      // Cadangan bila error di field Atas Nama (nonaktif) tidak tampil.
      await AppErrorDialog.show(context, message: 'Silakan cek rekening terlebih dahulu.');
      return;
    }

    final form = KycBankForm(
      bank: _bank!,
      accountNumber: _accountNoController.text.trim(),
      accountHolder: inquiry?.accountHolder ?? _accountNameController.text.trim(),
      inquiry: inquiry,
    );

    final profile = widget.editProfile;
    if (profile != null) {
      await saveProfile(profile.toSubmission(bank: form));
      return;
    }
    _draft.bank = form;

    if (KycEditMode.isActive(context)) {
      context.pop();
    } else {
      await context.push(AppRoutes.confirmationVerification);
    }
  }

  Future<void> _onInquiryState(BuildContext context, BankInquiryState state) async {
    switch (state) {
      case BankInquirySuccess(:final inquiry):
        setState(() {
          _inquiry = inquiry;
          _accountNameController.text = inquiry.accountHolder;
        });
      case BankInquiryFailure(:final message):
        await AppErrorDialog.show(context, message: message);
      case BankInquiryIdle():
      case BankInquiryChecking():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final keepOnBack = _isProfileEdit || KycEditMode.isActive(context);
    final page = PopScope(
      // Kembali ke Informasi Alamat → isian bank dihapus (kecuali "Ubah" dari
      // Review / profil).
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !keepOnBack) _draft.bank = null;
      },
      child: BlocConsumer<BankInquiryCubit, BankInquiryState>(
        bloc: _inquiryCubit,
        listener: _onInquiryState,
        builder: (context, state) => Stack(
          children: [
            _buildForm(context),
            // Loading layar penuh saat memuat daftar bank & cek rekening,
            // sama seperti login.
            BlocBuilder<BankListCubit, BankListState>(
              bloc: _bankListCubit,
              builder: (context, listState) => listState is BankListLoading || state is BankInquiryChecking
                  ? const AppLoading()
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
    return _isProfileEdit ? profileSaveScope(child: page) : page;
  }

  Bank? _bankInList(List<Bank> banks) {
    final bank = _bank;
    if (bank == null) return null;
    if (banks.contains(bank)) return bank;
    final name = bank.name.trim().toUpperCase();
    for (final b in banks) {
      if (b.name.trim().toUpperCase() == name) return b;
    }
    return null;
  }

  Widget _buildBankDropdown(BankListState listState) {
    final banks = listState.banks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppDropdownField<Bank>(
          label: 'Bank',
          hint: switch (listState) {
            BankListLoading() => 'Memuat daftar bank…',
            BankListFailure() => 'Daftar bank gagal dimuat',
            BankListLoaded() => 'Pilih nama bank',
          },
          enabled: listState is BankListLoaded,
          // Nilai harus ada di daftar; bank tersimpan cocok lewat kode bank,
          // atau lewat nama bila kodenya tersaring sebagai duplikat.
          value: _bankInList(banks),
          items: banks,
          itemLabel: (bank) => bank.name,
          onChanged: (v) => setState(() {
            _bank = v;
            _resetHolder();
          }),
          validator: (v) => v == null ? 'Bank wajib dipilih' : null,
        ),
        if (listState is BankListFailure)
          TextButton.icon(
            onPressed: () => unawaited(_bankListCubit.load(forceRefresh: true)),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Muat ulang'),
            style: TextButton.styleFrom(foregroundColor: AppColors.secondary500),
          ),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    return AppScaffoldWrapper(
      backgroundColor: AppColors.white,
      appBar: AppPageBar(
        title: _isProfileEdit ? 'Ubah Data Bank' : 'Verifikasi Akun',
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
                if (!_isProfileEdit) const VerificationStepper(currentStep: 2),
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

                      BlocConsumer<BankListCubit, BankListState>(
                        bloc: _bankListCubit,
                        listener: _onBankListState,
                        builder: (context, listState) => _buildBankDropdown(listState),
                      ),
                      const AppSpacer.md(),
                      AppTextField(
                        controller: _accountNoController,
                        label: 'Nomor Rekening',
                        hint: 'Masukkan nomor rekening',
                        keyboardType: TextInputType.number,
                        inputFormatters: AppInputFormatters.digitsOnly(),
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(() => _resetHolder(keepManualName: true)),
                        // Hanya untuk bank yang mewajibkan cek rekening.
                        suffix: _requiresCheck
                            ? Padding(
                                padding: const EdgeInsets.only(right: AppSpacings.xs),
                                child: TextButton(
                                  onPressed: _onCheckAccount,
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.secondary500,
                                    textStyle: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  child: const Text('Cek Rekening'),
                                ),
                              )
                            : null,
                        validator: AppValidators.compose([
                          AppValidators.required(message: 'Nomor rekening wajib diisi'),
                          AppValidators.minLength(6, message: 'Nomor rekening minimal 6 digit'),
                        ]),
                      ),
                      const AppSpacer.md(),
                      // Wajib cek rekening → terisi otomatis & nonaktif;
                      // tidak wajib → diisi manual.
                      AppTextField(
                        controller: _accountNameController,
                        label: 'Atas Nama',
                        hint: _requiresCheck ? 'Terisi otomatis setelah cek rekening' : 'Masukkan nama pemilik rekening',
                        enabled: !_requiresCheck,
                        validator: (v) {
                          if (!_requiresCheck) {
                            return (v?.trim().isEmpty ?? true) ? 'Nama pemilik rekening wajib diisi' : null;
                          }
                          return _requireHolder && _inquiry == null && !_holderFromProfile
                              ? 'Silakan cek rekening terlebih dahulu'
                              : null;
                        },
                      ),

                      const AppSpacer.lg(),

                      AppButton(
                        label: _isProfileEdit ? 'Simpan' : 'Lanjut',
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
