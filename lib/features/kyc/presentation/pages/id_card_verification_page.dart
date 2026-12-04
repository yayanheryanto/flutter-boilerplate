import 'dart:io';

import 'package:emas/core/constants/app_elevations.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/services/camera_service.dart';
import 'package:emas/features/kyc/domain/entities/account_type.dart';
import 'package:emas/features/kyc/domain/entities/ktp_data.dart';
import 'package:emas/features/kyc/presentation/bloc/ktp_ocr/ktp_ocr_cubit.dart';
import 'package:emas/features/kyc/presentation/kyc_navigation.dart';
import 'package:emas/features/kyc/presentation/state/kyc_draft_store.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:emas/core/utils/app_form_utils.dart';
import 'package:emas/core/constants/images.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';
import 'package:emas/shared/widgets/loading/app_loading.dart';
import 'package:emas/shared/widgets/pickers/wheel_date_picker.dart';
import 'package:emas/core/di/injection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:emas/features/kyc/presentation/widgets/verification_stepper.dart';
import 'package:sizer/sizer.dart';
import 'package:emas/core/utils/navigation_extension.dart';

class IdCardVerificationPage extends StatefulWidget {
  final AccountType accountType;

  /// Diisi bila dibuka dari "Ubah Profil" (lihat [KycProfileEdit]).
  final UserProfile? editProfile;

  const IdCardVerificationPage({
    super.key,
    required this.accountType,
    this.editProfile,
  });

  @override
  State<IdCardVerificationPage> createState() => IdCardVerificationPageState();
}

class IdCardVerificationPageState extends State<IdCardVerificationPage> with AppFormMixin<IdCardVerificationPage> {
  // ── Controllers ──────────────────────────────────────────────────────────────
  final _nikController = TextEditingController();
  final _namaController = TextEditingController();
  final _tempatLahirController = TextEditingController();
  final _dobController = TextEditingController();
  final _pekerjaanController = TextEditingController();

  // ── State ─────────────────────────────────────────────────────────────────────
  File? _ktpPhoto;
  DateTime? _selectedDob;
  String? _jenisKelamin;
  String? _kewarganegaraan;
  bool _isLoadingPhoto = false;

  /// OCR KTP. Form terkunci sampai OCR berhasil; NIK selalu terkunci.
  late final KtpOcrCubit _ocrCubit = getIt<KtpOcrCubit>();
  final _draft = getIt<KycDraftStore>();

  /// Ubah Profil: data dari profil, NIK & foto KTP terkunci, tanpa OCR.
  bool get _isProfileEdit => widget.editProfile != null;

  @override
  void initState() {
    super.initState();
    final profile = widget.editProfile?.profile;
    if (profile != null) {
      _fillFromProfile(profile);
      return;
    }
    // Dibuka lagi (mis. "Ubah" dari Review): pulihkan foto, hasil OCR, dan
    // isian terakhir tanpa OCR ulang.
    final ktp = _draft.ktp;
    final photoPath = _draft.ktpPhotoPath;
    if (ktp != null && photoPath != null) {
      _ocrCubit.restore(ktp, imagePath: photoPath);
      _ktpPhoto = File(photoPath);
      _fillFromKtp(ktp, notify: false);
      final identity = _draft.identity;
      if (identity != null) _fillFromIdentity(identity);
    }
  }

  void _fillFromIdentity(KycIdentityForm identity) {
    _nikController.text = identity.nik;
    _namaController.text = identity.name;
    _tempatLahirController.text = identity.birthPlace;
    _pekerjaanController.text = identity.occupation;
    _jenisKelamin = _genderLabel(identity.gender);
    _kewarganegaraan = identity.nationality;
    _selectedDob = identity.birthDate;
    _dobController.text = identity.birthDate == null ? '' : _dateFormat.format(identity.birthDate!);
  }

  void _fillFromProfile(ProfileInfo profile) {
    _nikController.text = profile.nik;
    _namaController.text = profile.fullName;
    _tempatLahirController.text = profile.birthPlace;
    _pekerjaanController.text = profile.occupation;
    _jenisKelamin = _jenisKelaminOptions.contains(profile.gender) ? profile.gender : null;
    _kewarganegaraan = _kewarganegaraanOptions.contains(profile.nationality) ? profile.nationality : null;
    _selectedDob = _dateFormat.tryParse(profile.birthDate);
    _dobController.text = _selectedDob == null ? '' : _dateFormat.format(_selectedDob!);
  }

  String? _genderLabel(KtpGender? gender) => switch (gender) {
        KtpGender.male => _jenisKelaminOptions[0],
        KtpGender.female => _jenisKelaminOptions[1],
        null => null,
      };

  final _dateFormat = DateFormat('d MMMM yyyy', 'id_ID');

  static const _jenisKelaminOptions = ['Laki-laki', 'Perempuan'];
  static const _kewarganegaraanOptions = ['WNI', 'WNA'];

  @override
  void dispose() {
    _nikController.dispose();
    _namaController.dispose();
    _tempatLahirController.dispose();
    _dobController.dispose();
    _pekerjaanController.dispose();
    _ocrCubit.close();
    super.dispose();
  }

  // ── Photo picker ──────────────────────────────────────────────────────────────

  Future<void> _showPhotoPicker() async {
    await AppCustomBottomSheet.show<void>(
      context,
      showCloseButton: false,
      contentPadding: const EdgeInsets.fromLTRB(
        AppSpacings.lg,
        AppSpacings.sm,
        AppSpacings.lg,
        AppSpacings.lg,
      ),
      content: _PhotoPickerContent(
        onCamera: () async {
          context.pop();
          await _capturePhoto(fromCamera: true);
        },
        onGallery: () async {
          context.pop();
          await _capturePhoto(fromCamera: false);
        },
      ),
    );
  }

  Future<void> _capturePhoto({required bool fromCamera}) async {
    setState(() => _isLoadingPhoto = true);
    try {
      // Kamera: halaman dengan bingkai KTP, hasil sudah dipotong ke bingkai.
      final file = fromCamera
          ? await context.push<File>(AppRoutes.ktpCamera)
          : await getIt<CameraService>().pickFromGallery(imageQuality: 85, maxWidth: 1600);

      if (file != null && mounted) {
        setState(() => _ktpPhoto = file);
        // Foto dikirim (base64) ke OCR; hasilnya mengisi form.
        await _ocrCubit.scan(file.path);
      }
    } catch (_) {
      if (mounted) AppSnackbar.error(context, 'Gagal membuka ${fromCamera ? 'kamera' : 'galeri'}. Pastikan izin sudah diberikan.');
    } finally {
      if (mounted) setState(() => _isLoadingPhoto = false);
    }
  }

  // ── OCR ───────────────────────────────────────────────────────────────────────

  Future<void> _onOcrState(BuildContext context, KtpOcrState state) async {
    switch (state) {
      case KtpOcrSuccess(:final data, :final imagePath):
        // Dipakai halaman Informasi Alamat & Review.
        _draft
          ..ktp = data
          ..ktpPhotoPath = imagePath;
        _fillFromKtp(data);
      case KtpOcrFailure(:final message):
        // Kembalikan foto ke yang terakhir berhasil dibaca (atau kosong),
        // agar foto & NIK yang tampil selalu sesuai.
        final last = state.lastSuccess;
        setState(() => _ktpPhoto = last == null ? null : File(last.imagePath));
        await AppErrorDialog.show(context, message: message);
      case KtpOcrInitial():
      case KtpOcrScanning():
        break;
    }
  }

  void _fillFromKtp(KtpData data, {bool notify = true}) {
    void apply() {
      _nikController.text = data.nik;
      _namaController.text = data.name ?? '';
      _tempatLahirController.text = data.birthPlace ?? '';
      _pekerjaanController.text = data.occupation ?? '';
      _jenisKelamin = _genderLabel(data.gender);
      _kewarganegaraan = _kewarganegaraanOptions.contains(data.nationality) ? data.nationality : null;
      _selectedDob = data.birthDate;
      _dobController.text = data.birthDate == null ? '' : _dateFormat.format(data.birthDate!);
    }

    if (notify) {
      setState(apply);
    } else {
      apply();
    }
  }

  // ── Date picker ───────────────────────────────────────────────────────────────

  Future<void> _pickDob() async {
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => WheelDatePicker(
        initialDate: _selectedDob ?? DateTime(1990),
        firstDate: DateTime(1900),
        lastDate: DateTime.now().subtract(
          const Duration(days: 365 * 15), //minimal 17 tahun
        ),
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDob = picked;
        _dobController.text = _dateFormat.format(picked);
      });
    }
  }

  // ── Submit ────────────────────────────────────────────────────────────────────

  Future<void> _onSubmit() async {
    // Semua field wajib diisi; error tampil di bawah field yang kosong.
    if (!validateForm()) return;

    if (_isProfileEdit) {
      // TODO(api): kirim perubahan profil, lalu kembali & muat ulang profil.
      AppSnackbar.info(context, KycProfileEdit.saveUnavailableMessage);
      return;
    }

    _draft.identity = KycIdentityForm(
      nik: _nikController.text.trim(),
      name: _namaController.text.trim(),
      gender: switch (_jenisKelamin) {
        'Laki-laki' => KtpGender.male,
        'Perempuan' => KtpGender.female,
        _ => null,
      },
      birthPlace: _tempatLahirController.text.trim(),
      birthDate: _selectedDob,
      occupation: _pekerjaanController.text.trim(),
      nationality: _kewarganegaraan,
    );

    if (KycEditMode.isActive(context)) {
      context.pop();
    } else {
      await context.push(AppRoutes.addressVerification);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<KtpOcrCubit, KtpOcrState>(
      bloc: _ocrCubit,
      listener: _onOcrState,
      builder: _buildPage,
    );
  }

  Widget _buildPage(BuildContext context, KtpOcrState ocrState) {
    final isScanning = ocrState is KtpOcrScanning;
    // Field (selain foto) baru aktif setelah foto KTP berhasil dibaca.
    final formEnabled = _isProfileEdit || (!isScanning && ocrState.lastSuccess != null);

    return Stack(
      children: [
        AppScaffoldWrapper(
      backgroundColor: AppColors.white,
      appBar: AppPageBar(
        title: _isProfileEdit ? 'Ubah Profil' : 'Verifikasi Akun',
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
                if (!_isProfileEdit)
                  VerificationStepper(
                    currentStep: 0,
                    accountType: widget.accountType,
                  ),
                Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: AppSpacings.md,
                    vertical: AppSpacings.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppSpacer.sm(),
                      // Card with photo
                      if (_isProfileEdit)
                        _KtpPhotoReadOnlyCard(photoUrl: widget.editProfile?.profile?.ktpPhotoUrl)
                      else
                        _KtpPhotoCard(
                          photo: _ktpPhoto,
                          // Saat OCR, loading layar penuh yang tampil.
                          isLoading: _isLoadingPhoto && !isScanning,
                          onTap: _showPhotoPicker,
                          accountType: widget.accountType,
                        ),
                      const AppSpacer.lg(),

                      // NIK
                      AppTextField(
                        controller: _nikController,
                        label: 'NIK KTP',
                        hint: 'Terisi otomatis dari foto KTP',
                        // NIK dari OCR tidak boleh diubah user.
                        enabled: false,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: AppInputFormatters.digitsOnly(),
                        validator: AppValidators.compose([
                          AppValidators.required(message: 'NIK KTP wajib diisi'),
                          AppValidators.exactLength(16, message: 'NIK harus 16 digit'),
                        ]),
                      ),
                      const AppSpacer.md(),

                      // Nama
                      AppTextField(
                        controller: _namaController,
                        label: 'Nama Lengkap Sesuai KTP',
                        hint: 'Masukkan nama lengkap Anda',
                        enabled: formEnabled,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        inputFormatters: AppInputFormatters.lettersOnly(),
                        validator: AppValidators.compose([
                          AppValidators.required(message: 'Nama lengkap wajib diisi'),
                          AppValidators.minLength(3, message: 'Nama minimal 3 karakter'),
                        ]),
                      ),
                      const AppSpacer.md(),

                      // Jenis Kelamin
                      AppDropdownField(
                        label: 'Jenis Kelamin',
                        hint: 'Pilih jenis kelamin',
                        value: _jenisKelamin,
                        items: _jenisKelaminOptions,
                        enabled: formEnabled,
                        onChanged: (v) => setState(() => _jenisKelamin = v),
                        validator: (v) => v == null ? 'Jenis kelamin wajib dipilih' : null,
                      ),
                      const AppSpacer.md(),

                      // Tempat Lahir
                      AppTextField(
                        controller: _tempatLahirController,
                        label: 'Tempat Lahir',
                        hint: 'Masukkan tempat lahir Anda',
                        enabled: formEnabled,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        validator: AppValidators.required(message: 'Tempat lahir wajib diisi'),
                      ),
                      const AppSpacer.md(),

                      // Tanggal Lahir
                      AppTextField(
                        controller: _dobController,
                        label: 'Tanggal Lahir',
                        hint: 'Pilih tanggal lahir',
                        readOnly: true,
                        enabled: formEnabled,
                        onTap: formEnabled ? _pickDob : null,
                        suffix: const Icon(Icons.calendar_today_outlined, size: 18),
                        validator: (_) => _selectedDob == null ? 'Tanggal lahir wajib diisi' : null,
                      ),
                      const AppSpacer.md(),

                      // Pekerjaan
                      AppTextField(
                        controller: _pekerjaanController,
                        label: 'Pekerjaan',
                        hint: 'Masukkan pekerjaan Anda',
                        enabled: formEnabled,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.done,
                        validator: AppValidators.required(message: 'Pekerjaan wajib diisi'),
                      ),
                      const AppSpacer.md(),

                      // Kewarganegaraan
                      AppDropdownField(
                        label: 'Kewarganegaraan',
                        hint: 'Pilih kewarganegaraan',
                        value: _kewarganegaraan,
                        items: _kewarganegaraanOptions,
                        enabled: formEnabled,
                        onChanged: (v) => setState(() => _kewarganegaraan = v),
                        validator: (v) => v == null ? 'Kewarganegaraan wajib dipilih' : null,
                      ),
                      const AppSpacer.xl(),
                      AppButton(
                        label: _isProfileEdit ? 'Simpan' : 'Lanjut',
                        onPressed: formEnabled ? _onSubmit : null,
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
    ),
        // Loading layar penuh saat OCR, sama seperti saat login.
        if (isScanning) const AppLoading(),
      ],
    );
  }
}

// ─── KTP Photo Card ───────────────────────────────────────────────────────────

class _KtpPhotoCard extends StatelessWidget {
  final File? photo;
  final bool isLoading;
  final VoidCallback onTap;
  final AccountType accountType;

  const _KtpPhotoCard({
    required this.photo,
    required this.isLoading,
    required this.onTap,
    required this.accountType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFDF6EE),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: const Border(
          left: BorderSide(
            color: AppColors.neutral200,
            width: 0.8,
          ),
          right: BorderSide(
            color: AppColors.neutral200,
            width: 0.8,
          ),
          bottom: BorderSide(
            color: AppColors.neutral200,
            width: 0.8,
          ),
          top: BorderSide(
            color: AppColors.neutral200,
            width: 0.8,
          ),
        ),
      ),
      padding: const EdgeInsets.all(AppSpacings.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'Verifikasi ${accountType == AccountType.personal ? 'KTP' : 'NPWP'}',
            variant: AppTextVariant.titleMedium,
            fontWeight: FontWeight.bold,
          ),
          const AppSpacer.md(),

          // Photo area — sudut membulat pada foto itu sendiri (ClipRRect di
          // dalam Center, agar tidak ikut melebar selebar kartu).
          Center(
            child: photo != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Image.file(
                      photo!,
                      height: 18.h,
                      width: 58.w,
                      fit: BoxFit.cover,
                    ),
                  )
                : SizedBox(
                    height: 18.h,
                    width: 58.w,
                    child: Image.asset(
                      Images.placeholderIdCard,
                      fit: BoxFit.contain,
                    ),
                  ),
          ),
          const AppSpacer.md(),

          // Foto Ulang button
          AppButton(
            label: isLoading
                ? 'Memproses...'
                : photo == null
                    ? 'Ambil Foto'
                    : 'Foto Ulang',
            variant: AppButtonVariant.outlined,
            backgroundColor: AppColors.white,
            onPressed: isLoading ? null : onTap,
            isLoading: isLoading,
            foregroundColor: AppColors.textPrimary,
            borderColor: AppColors.primary500,
            borderWidth: 1,
            borderRadius: 25,
          ),
        ],
      ),
    );
  }
}

// ─── KTP Photo (Ubah Profil, tidak bisa diganti) ──────────────────────────────

class _KtpPhotoReadOnlyCard extends StatelessWidget {
  final String? photoUrl;

  const _KtpPhotoReadOnlyCard({this.photoUrl});

  @override
  Widget build(BuildContext context) {
    final placeholder = Image.asset(Images.placeholderIdCard, fit: BoxFit.contain);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFDF6EE),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.neutral200, width: 0.8),
      ),
      padding: const EdgeInsets.all(AppSpacings.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            'Foto KTP',
            variant: AppTextVariant.titleMedium,
            fontWeight: FontWeight.bold,
          ),
          const AppSpacer.md(),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox(
                height: 18.h,
                width: 58.w,
                child: photoUrl == null
                    ? placeholder
                    : Image.network(
                        photoUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => placeholder,
                      ),
              ),
            ),
          ),
          const AppSpacer.md(),
          const AppText(
            'Foto KTP dan NIK tidak dapat diubah.',
            variant: AppTextVariant.bodySmall,
            color: AppColors.textLabel,
          ),
        ],
      ),
    );
  }
}

// ─── Photo Picker Bottom Sheet Content ───────────────────────────────────────

class _PhotoPickerContent extends StatelessWidget {
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  const _PhotoPickerContent({
    required this.onCamera,
    required this.onGallery,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Close button
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            icon: const Icon(
              Icons.close_rounded,
              size: 24,
              color: Colors.grey,
            ),
            onPressed: () => context.pop(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ),
        const AppSpacer.md(),

        const AppText(
          'Media Pengambilan Foto',
          variant: AppTextVariant.headlineSmall,
          fontWeight: FontWeight.bold,
        ),
        const AppSpacer.xl(),

        // Options row
        Row(
          children: [
            Expanded(
              child: _PhotoOption(
                icon: Icons.camera_alt_outlined,
                label: 'Foto dari kamera',
                onTap: onCamera,
                image: 'assets/images/svg/camera.svg',
              ),
            ),
            Expanded(
              child: _PhotoOption(
                icon: Icons.photo_library_outlined,
                label: 'Pilih dari gallery',
                image: 'assets/images/svg/gallery.svg',
                onTap: onGallery,
              ),
            ),
          ],
        ),
        const AppSpacer.lg(),
      ],
    );
  }
}

class _PhotoOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String image;

  const _PhotoOption({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            image,
            width: 42,
          ),
          const AppSpacer.md(),
          AppText(
            label,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.75),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
