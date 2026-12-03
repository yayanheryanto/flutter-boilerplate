import 'package:emas/core/constants/app_elevations.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/utils/app_form_utils.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/kyc/domain/entities/ktp_data.dart';
import 'package:emas/features/kyc/presentation/kyc_navigation.dart';
import 'package:emas/features/kyc/presentation/state/kyc_draft_store.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:emas/features/kyc/presentation/widgets/verification_stepper.dart';
import 'package:emas/core/utils/navigation_extension.dart';

class AddressVerificationPage extends StatelessWidget {
  /// Diisi bila dibuka dari "Ubah Alamat" (lihat [KycProfileEdit]).
  final UserProfile? editProfile;

  const AddressVerificationPage({super.key, this.editProfile});

  @override
  Widget build(BuildContext context) {
    return _AddressVerificationContent(editAddress: editProfile?.address, isProfileEdit: editProfile != null);
  }
}

class _AddressVerificationContent extends StatefulWidget {
  final AddressInfo? editAddress;
  final bool isProfileEdit;

  const _AddressVerificationContent({this.editAddress, this.isProfileEdit = false});

  @override
  State<_AddressVerificationContent> createState() => _AddressVerificationContentState();
}

class _AddressVerificationContentState extends State<_AddressVerificationContent> with AppFormMixin<_AddressVerificationContent> {
  final _addressController = TextEditingController();
  final _rtController = TextEditingController();
  final _rwController = TextEditingController();
  final _provinceController = TextEditingController();
  final _cityController = TextEditingController();
  final _districtController = TextEditingController();
  final _villageController = TextEditingController();

  final _draft = getIt<KycDraftStore>();
  String? _province;
  String? _city;
  String? _district;
  String? _village;

  // TODO(api): ganti dengan daftar wilayah dari backend.
  final _provinceOptions = ['DKI Jakarta', 'Jawa Barat'];
  final _cityOptions = ['Jakarta', 'Bandung'];
  final _districtOptions = ['Kebon Jeruk', 'Dipatiukur'];
  final _villageOptions = ['Kedoya', 'Sekeloa'];

  @override
  void initState() {
    super.initState();
    final editAddress = widget.editAddress;
    if (editAddress != null) {
      _fillFromProfile(editAddress);
      return;
    }
    // Isian terakhir (dibuka lagi dari Review) atau, bila belum ada, dari OCR KTP.
    final saved = _draft.address;
    final ktp = _draft.ktp;
    if (saved != null) {
      _fillFromSaved(saved);
    } else if (ktp != null) {
      _fillFromKtp(ktp);
    }
  }

  /// Isi alamat dari hasil OCR KTP. Semua field tetap bisa diedit.
  void _fillFromKtp(KtpData ktp) {
    _addressController.text = ktp.address ?? '';
    _rtController.text = ktp.rt ?? '';
    _rwController.text = ktp.rw ?? '';
    _province = _optionFor(_provinceOptions, ktp.province);
    _city = _optionFor(_cityOptions, ktp.city);
    _district = _optionFor(_districtOptions, ktp.district);
    _village = _optionFor(_villageOptions, ktp.village);
  }

  void _fillFromProfile(AddressInfo address) {
    _addressController.text = address.address;
    _rtController.text = address.rt;
    _rwController.text = address.rw;
    _province = _optionFor(_provinceOptions, address.province);
    _city = _optionFor(_cityOptions, address.city);
    _district = _optionFor(_districtOptions, address.district);
    _village = _optionFor(_villageOptions, address.subDistrict);
  }

  void _fillFromSaved(KycAddressForm saved) {
    _addressController.text = saved.address;
    _rtController.text = saved.rt;
    _rwController.text = saved.rw;
    _province = _optionFor(_provinceOptions, saved.province);
    _city = _optionFor(_cityOptions, saved.city);
    _district = _optionFor(_districtOptions, saved.district);
    _village = _optionFor(_villageOptions, saved.village);
  }

  /// Pilihan yang cocok dengan [value] (tanpa beda huruf besar/kecil). Bila
  /// belum ada di daftar, [value] ditambahkan agar hasil OCR tetap terpilih.
  String? _optionFor(List<String> options, String? value) {
    final v = value?.trim();
    if (v == null || v.isEmpty) return null;
    for (final option in options) {
      if (option.toLowerCase() == v.toLowerCase()) return option;
    }
    options.add(v);
    return v;
  }

  @override
  void dispose() {
    _addressController.dispose();
    _rtController.dispose();
    _rwController.dispose();
    _provinceController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _villageController.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    if (widget.isProfileEdit) {
      if (!validateForm()) return;
      // TODO(api): kirim perubahan alamat, lalu kembali & muat ulang profil.
      AppSnackbar.info(context, KycProfileEdit.saveUnavailableMessage);
      return;
    }

    // Validasi form sementara belum diaktifkan (tombol langsung lanjut);
    // aktifkan dengan: if (!validateForm()) return;

    _draft.address = KycAddressForm(
      address: _addressController.text.trim(),
      rt: _rtController.text.trim(),
      rw: _rwController.text.trim(),
      province: _province,
      city: _city,
      district: _district,
      village: _village,
    );

    if (KycEditMode.isActive(context)) {
      context.pop();
    } else {
      await context.push(AppRoutes.bankVerification);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffoldWrapper(
      backgroundColor: AppColors.white,
      appBar: AppPageBar(
        title: widget.isProfileEdit ? 'Ubah Alamat' : 'Verifikasi Akun',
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
                if (!widget.isProfileEdit) const VerificationStepper(currentStep: 1),
                Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: AppSpacings.md,
                    vertical: AppSpacings.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const AppText(
                        'Tempat Tinggal Domisili',
                        variant: AppTextVariant.titleMedium,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),

                      const AppSpacer.md(),
                      AppTextField(
                        controller: _addressController,
                        label: 'Alamat',
                        hint: 'Masukkan alamat domisili',
                        keyboardType: TextInputType.streetAddress,
                        textInputAction: TextInputAction.next,
                        validator: AppValidators.compose([
                          AppValidators.required(message: 'Alamat wajib diisi'),
                        ]),
                      ),
                      const AppSpacer.md(),

                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: _rtController,
                              label: 'RT',
                              hint: 'Masukkan RT',
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: AppInputFormatters.digitsOnly(),
                              validator: AppValidators.compose([
                                AppValidators.required(message: 'RT wajib diisi'),
                                AppValidators.maxLength(3, message: 'Maksimal 3 karakter'),
                              ]),
                            ),
                          ),

                          const AppSpacer.md(horizontal: true,),


                          Expanded(
                            child: AppTextField(
                              controller: _rwController,
                              label: 'RW',
                              hint: 'Masukkan RW',
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: AppInputFormatters.digitsOnly(),
                              validator: AppValidators.compose([
                                AppValidators.required(message: 'RT wajib diisi'),
                                AppValidators.maxLength(3, message: 'Maksimal 3 karakter'),
                              ]),
                            ),
                          ),
                        ],
                      ),

                      const AppSpacer.md(),

                      AppDropdownField(
                        label: 'Provinsi',
                        hint: 'Pilih provinsi domisili',
                        value: _province,
                        items: _provinceOptions,
                        onChanged: (v) => setState(() => _province = v),
                        validator: (v) => v == null ? 'Provinsi wajib dipilih' : null,
                      ),
                      const AppSpacer.md(),

                      AppDropdownField(
                        label: 'Kota',
                        hint: 'Pilih kota domisili',
                        value: _city,
                        items: _cityOptions,
                        onChanged: (v) => setState(() => _city = v),
                        validator: (v) => v == null ? 'Kota wajib dipilih' : null,
                      ),
                      const AppSpacer.md(),

                      AppDropdownField(
                        label: 'Kecamatan',
                        hint: 'Pilih kecamatan domisili',
                        value: _district,
                        items: _districtOptions,
                        onChanged: (v) => setState(() => _district = v),
                        validator: (v) => v == null ? 'Kecamatan wajib dipilih' : null,
                      ),
                      const AppSpacer.md(),

                      AppDropdownField(
                        label: 'Kelurahan',
                        hint: 'Pilih kelurahan domisili',
                        value: _village,
                        items: _villageOptions,
                        onChanged: (v) => setState(() => _village = v),
                        validator: (v) => v == null ? 'Kelurahan wajib dipilih' : null,
                      ),
                      const AppSpacer.lg(),

                      AppButton(
                        label: widget.isProfileEdit ? 'Simpan' : 'Lanjut',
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
