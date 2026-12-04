import 'dart:async';

import 'package:emas/core/constants/app_elevations.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/utils/app_form_utils.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/kyc/domain/entities/region.dart';
import 'package:emas/features/kyc/presentation/bloc/address_region/address_region_cubit.dart';
import 'package:emas/features/kyc/presentation/kyc_navigation.dart';
import 'package:emas/features/kyc/presentation/state/kyc_draft_store.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';
import 'package:emas/shared/widgets/loading/app_loading.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
  final _postalCodeController = TextEditingController();

  final _draft = getIt<KycDraftStore>();
  final _regionCubit = getIt<AddressRegionCubit>();

  @override
  void initState() {
    super.initState();
    // Isian awal: alamat profil (Ubah Alamat) atau isian terakhir (dibuka lagi
    // dari Review / kembali dari Data Bank). Tidak diambil dari OCR KTP:
    // alamat domisili bisa berbeda dengan alamat di KTP.
    final editAddress = widget.editAddress;
    final saved = _draft.address;
    if (editAddress != null) {
      _addressController.text = editAddress.address;
      _rtController.text = editAddress.rt;
      _rwController.text = editAddress.rw;
      _postalCodeController.text = editAddress.postalCode;
      unawaited(_regionCubit.start(
        province: (id: null, name: editAddress.province),
        city: (id: null, name: editAddress.city),
        district: (id: null, name: editAddress.district),
        village: (id: null, name: editAddress.subDistrict),
      ));
    } else if (saved != null) {
      _addressController.text = saved.address;
      _rtController.text = saved.rt;
      _rwController.text = saved.rw;
      _postalCodeController.text = saved.postalCode;
      unawaited(_regionCubit.start(
        province: _pick(saved.province),
        city: _pick(saved.city),
        district: _pick(saved.district),
        village: _pick(saved.village),
      ));
    } else {
      unawaited(_regionCubit.start());
    }
  }

  static RegionPick? _pick(Region? region) => region == null ? null : (id: region.id, name: region.name);

  @override
  void dispose() {
    _addressController.dispose();
    _rtController.dispose();
    _rwController.dispose();
    _postalCodeController.dispose();
    unawaited(_regionCubit.close());
    super.dispose();
  }

  /// Kelurahan dipilih → Kode Pos diisi dari data kelurahan (tetap bisa diubah).
  void _onVillageChanged(Region? village) {
    _regionCubit.selectVillage(village);
    final postalCode = village?.postalCode;
    if (postalCode != null) _postalCodeController.text = postalCode;
  }

  Future<void> _onSubmit() async {
    // Semua field wajib; error tampil di bawah field yang belum valid.
    if (!validateForm()) return;

    if (widget.isProfileEdit) {
      // TODO(api): kirim perubahan alamat, lalu kembali & muat ulang profil.
      AppSnackbar.info(context, KycProfileEdit.saveUnavailableMessage);
      return;
    }

    final regions = _regionCubit.state;
    _draft.address = KycAddressForm(
      address: _addressController.text.trim(),
      rt: _rtController.text.trim(),
      rw: _rwController.text.trim(),
      province: regions.province,
      city: regions.city,
      district: regions.district,
      village: regions.village,
      postalCode: _postalCodeController.text.trim(),
    );

    if (KycEditMode.isActive(context)) {
      context.pop();
    } else {
      await context.push(AppRoutes.bankVerification);
    }
  }

  /// Dropdown satu tingkat wilayah. Aktif bila tingkat di atasnya sudah
  /// dipilih dan daftarnya sudah dimuat.
  Widget _regionDropdown({
    required AddressRegionState state,
    required RegionLevel level,
    required String label,
    required Region? value,
    required List<Region> items,
    required bool parentSelected,
    required ValueChanged<Region?> onChanged,
  }) {
    final loading = state.loadingLevel == level;
    final failed = state.failedLevel == level;
    final name = label.toLowerCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppDropdownField<Region>(
          label: label,
          hint: failed
              ? 'Daftar $name gagal dimuat'
              : parentSelected
                  ? 'Pilih $name domisili'
                  : 'Pilih ${_parentLabel(level)} terlebih dahulu',
          enabled: parentSelected && !loading && items.isNotEmpty,
          value: items.contains(value) ? value : null,
          items: items,
          itemLabel: (r) => r.name,
          onChanged: onChanged,
          validator: (v) => v == null ? '$label wajib dipilih' : null,
        ),
        if (failed)
          TextButton.icon(
            onPressed: () => unawaited(_regionCubit.retry()),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Muat ulang'),
            style: TextButton.styleFrom(foregroundColor: AppColors.secondary500),
          ),
      ],
    );
  }

  static String _parentLabel(RegionLevel level) => switch (level) {
        RegionLevel.province => '',
        RegionLevel.city => 'provinsi',
        RegionLevel.district => 'kota',
        RegionLevel.village => 'kecamatan',
      };

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _buildForm(context),
        // Loading layar penuh saat memuat daftar wilayah, sama seperti login.
        BlocBuilder<AddressRegionCubit, AddressRegionState>(
          bloc: _regionCubit,
          buildWhen: (a, b) => (a.loadingLevel == null) != (b.loadingLevel == null),
          builder: (context, state) => state.loadingLevel != null ? const AppLoading() : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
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
                              inputFormatters: [
                                ...AppInputFormatters.digitsOnly(),
                                LengthLimitingTextInputFormatter(3),
                              ],
                              validator: AppValidators.compose([
                                AppValidators.required(message: 'RT wajib diisi'),
                                AppValidators.exactLength(3, message: 'RT harus 3 digit, mis. 001'),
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
                              inputFormatters: [
                                ...AppInputFormatters.digitsOnly(),
                                LengthLimitingTextInputFormatter(3),
                              ],
                              validator: AppValidators.compose([
                                AppValidators.required(message: 'RW wajib diisi'),
                                AppValidators.exactLength(3, message: 'RW harus 3 digit, mis. 001'),
                              ]),
                            ),
                          ),
                        ],
                      ),

                      const AppSpacer.md(),

                      BlocBuilder<AddressRegionCubit, AddressRegionState>(
                        bloc: _regionCubit,
                        builder: (context, state) => Column(
                          children: [
                            _regionDropdown(
                              state: state,
                              level: RegionLevel.province,
                              label: 'Provinsi',
                              value: state.province,
                              items: state.provinces,
                              parentSelected: true,
                              onChanged: (v) => unawaited(_regionCubit.selectProvince(v)),
                            ),
                            const AppSpacer.md(),
                            _regionDropdown(
                              state: state,
                              level: RegionLevel.city,
                              label: 'Kota',
                              value: state.city,
                              items: state.cities,
                              parentSelected: state.province != null,
                              onChanged: (v) => unawaited(_regionCubit.selectCity(v)),
                            ),
                            const AppSpacer.md(),
                            _regionDropdown(
                              state: state,
                              level: RegionLevel.district,
                              label: 'Kecamatan',
                              value: state.district,
                              items: state.districts,
                              parentSelected: state.city != null,
                              onChanged: (v) => unawaited(_regionCubit.selectDistrict(v)),
                            ),
                            const AppSpacer.md(),
                            _regionDropdown(
                              state: state,
                              level: RegionLevel.village,
                              label: 'Kelurahan',
                              value: state.village,
                              items: state.villages,
                              parentSelected: state.district != null,
                              onChanged: _onVillageChanged,
                            ),
                          ],
                        ),
                      ),
                      const AppSpacer.md(),

                      AppTextField(
                        controller: _postalCodeController,
                        label: 'Kode Pos',
                        hint: 'Masukkan kode pos',
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          ...AppInputFormatters.digitsOnly(),
                          LengthLimitingTextInputFormatter(5),
                        ],
                        validator: AppValidators.compose([
                          AppValidators.required(message: 'Kode pos wajib diisi'),
                          AppValidators.exactLength(5, message: 'Kode pos harus 5 digit'),
                        ]),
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
