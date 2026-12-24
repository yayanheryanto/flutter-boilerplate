import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:emas/core/di/injection.dart';
import 'package:emas/features/kyc/domain/entities/ktp_data.dart';
import 'package:emas/features/kyc/domain/entities/kyc_submission.dart';
import 'package:emas/features/kyc/presentation/bloc/kyc_submit/kyc_submit_cubit.dart';
import 'package:emas/features/kyc/presentation/state/kyc_draft_store.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';
import 'package:emas/shared/widgets/design_system.dart';
import 'package:emas/shared/widgets/loading/app_loading.dart';

/// Simpan perubahan dari Pengaturan Profil (Ubah Profil / Alamat / Data Bank)
/// ke endpoint yang sama dengan submit verifikasi (`/profile/verify-data`).
///
/// Berhasil → toast, lalu kembali dengan hasil `true` (profil dimuat ulang).
/// Gagal → popup; isian tetap.
mixin ProfileEditSave<W extends StatefulWidget> on State<W> {
  late final KycSubmitCubit _saveCubit = getIt<KycSubmitCubit>();

  Future<void> saveProfile(KycSubmission submission) async {
    FocusScope.of(context).unfocus();
    if (submission == submission.previous) {
      AppToast.info('Tidak ada data yang diubah.');
      return;
    }
    await _saveCubit.submit(submission);
  }

  @override
  void dispose() {
    unawaited(_saveCubit.close());
    super.dispose();
  }

  /// Bungkus halaman: loading layar penuh & back diblok selama menyimpan.
  Widget profileSaveScope({required Widget child}) {
    return BlocConsumer<KycSubmitCubit, KycSubmitState>(
      bloc: _saveCubit,
      listener: (context, state) {
        switch (state) {
          case KycSubmitSuccess():
            AppToast.success('Data berhasil diperbarui.');
            context.pop(true);
          case KycSubmitFailure(:final message):
            unawaited(AppErrorDialog.show(context, message: message));
          case KycSubmitIdle():
          case KycSubmitInProgress():
            break;
        }
      },
      builder: (context, state) => PopScope(
        canPop: state is! KycSubmitInProgress,
        child: Stack(
          children: [
            child,
            if (state is KycSubmitInProgress) const AppLoading(),
          ],
        ),
      ),
    );
  }
}

extension ProfileEditSubmission on UserProfile {
  /// Data profil dengan bagian yang diubah diganti [identity] / [address] /
  /// [bank]. Yang dikirim hanya field yang berbeda dari data saat ini.
  KycSubmission toSubmission({KycIdentityForm? identity, KycAddressForm? address, KycBankForm? bank}) {
    final isEdited = identity != null || address != null || bank != null;
    final info = profile;
    final currentAddress = this.address;
    final currentBank = this.bank;

    return KycSubmission(
      previous: isEdited ? toSubmission() : null,
      nik: info?.nik ?? '',
      name: identity?.name ?? info?.fullName ?? '',
      gender: identity != null
          ? identity.gender
          : switch (info?.gender) {
              'Laki-laki' => KtpGender.male,
              'Perempuan' => KtpGender.female,
              _ => null,
            },
      birthPlace: identity?.birthPlace ?? info?.birthPlace ?? '',
      birthDate: identity != null
          ? identity.birthDate
          : DateFormat('d MMMM yyyy', 'id_ID').tryParse(info?.birthDate ?? ''),
      occupation: identity?.occupation ?? info?.occupation ?? '',
      nationality: identity != null ? identity.nationality : info?.nationality,
      address: address?.address ?? currentAddress?.address ?? '',
      rt: address?.rt ?? currentAddress?.rt ?? '',
      rw: address?.rw ?? currentAddress?.rw ?? '',
      provinceId: address != null ? address.province?.id : currentAddress?.provinceId,
      cityId: address != null ? address.city?.id : currentAddress?.cityId,
      districtId: address != null ? address.district?.id : currentAddress?.districtId,
      villageId: address != null ? address.village?.id : currentAddress?.subDistrictId,
      bankId: bank?.bank.id ?? currentBank?.bankId ?? '',
      bankAccount: bank?.accountNumber ?? currentBank?.accountNumber ?? '',
      bankAccountName: bank?.accountHolder ?? currentBank?.accountHolderName ?? '',
    );
  }
}
