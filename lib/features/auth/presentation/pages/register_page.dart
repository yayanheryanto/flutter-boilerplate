import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/responsive/responsive_context_extension.dart';
import 'package:emas/core/utils/app_form_utils.dart';
import 'package:emas/core/utils/navigator_key.dart';
import 'package:emas/features/auth/domain/entities/otp_purpose.dart';
import 'package:emas/features/auth/presentation/bloc/register/register_bloc.dart';
import 'package:emas/features/auth/presentation/models/otp_page_args.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:emas/core/utils/navigation_extension.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RegisterBloc>(),
      child: const _RegisterPageContent(),
    );
  }
}

class _RegisterPageContent extends StatefulWidget {
  const _RegisterPageContent();

  @override
  State<_RegisterPageContent> createState() => _RegisterPageContentState();
}

class _RegisterPageContentState extends State<_RegisterPageContent> with AppFormMixin<_RegisterPageContent> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _agreedToTerms = false;

  /// Tampilkan error S&K di bawah checkbox (seperti error text field) setelah
  /// user menekan Daftar tanpa mencentang.
  bool _showTermsError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    // Tombol selalu aktif; form & S&K divalidasi bersamaan saat ditekan
    // sehingga semua error langsung terlihat sekaligus.
    final isFormValid = validateForm();
    setState(() => _showTermsError = !_agreedToTerms);
    if (!isFormValid || !_agreedToTerms) return;

    context.read<RegisterBloc>().add(
          RegisterSubmitted(
            name: _nameController.text,
            phone: _phoneController.text,
            email: _emailController.text,
            password: _passwordController.text,
            passwordConfirmation: _confirmPasswordController.text,
            termsAccepted: _agreedToTerms,
          ),
        );
  }

  void _clearServerError(String field) {
    context.read<RegisterBloc>().add(RegisterFieldEdited(field));
  }

  Future<void> _onRegistered(RegisterSuccess state) async {
    AppSnackbar.success(context, 'Pendaftaran berhasil, ${state.user.name}');
    // OTP di-request oleh OtpBloc saat halaman OTP dibuka (verificationId kosong).
    await context.push(
      AppRoutes.otp,
      extra: OtpPageArgs(
        purpose: OtpPurpose.register,
        destination: state.user.phone,
      ).toExtra(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffoldWrapper(
      backgroundColor: AppColors.background,
      appBar: AppPageBar(
        onBack: () => context.popOrGo(AppRoutes.login),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppSpacer.md(),
              BlocConsumer<RegisterBloc, RegisterState>(
                listenWhen: (prev, curr) => curr is RegisterSuccess || (curr is RegisterFailure && prev is RegisterInProgress),
                listener: (context, state) async {
                  switch (state) {
                    case final RegisterSuccess success:
                      await _onRegistered(success);
                    case RegisterFailure(:final message, :final fieldErrors):
                      // Error per field sudah tampil di bawah field terkait.
                      if (fieldErrors.isEmpty) await AppErrorDialog.show(context, message: message);
                    case RegisterInitial() || RegisterInProgress():
                      break;
                  }
                },
                builder: (context, state) {
                  final isLoading = state is RegisterInProgress;
                  final fieldErrors = state.fieldErrors;

                  return Form(
                    key: formKey,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.responsive(
                          mobile: 20.0,
                          tablet: AppSpacings.xxl,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AppText(
                            'Daftar Sekarang',
                            variant: AppTextVariant.headlineLarge,
                            color: AppColors.secondary500,
                            fontWeight: FontWeight.w800,
                          ),
                          const AppSpacer(12),
                          const AppText(
                            'Dengan punya akun, kamu bisa akses semua layanan di EMAS',
                            variant: AppTextVariant.titleSmall,
                          ),
                          const AppSpacer.lg(),
                          AppTextField(
                            controller: _nameController,
                            errorText: fieldErrors['name'],
                            onChanged: (_) => _clearServerError('name'),
                            label: 'Nama Lengkap',
                            hint: 'Masukkan nama lengkap sesuai KTP',
                            keyboardType: TextInputType.name,
                            textInputAction: TextInputAction.next,
                            inputFormatters: AppInputFormatters.lettersOnly(),
                            validator: AppValidators.compose([
                              AppValidators.required(
                                message: 'Nama lengkap belum diisi',
                              ),
                              AppValidators.minLength(
                                3,
                                message: 'Nama minimal 3 karakter',
                              ),
                            ]),
                          ),
                          const AppSpacer.md(),
                          AppTextField(
                            controller: _phoneController,
                            errorText: fieldErrors['phone'],
                            onChanged: (_) => _clearServerError('phone'),
                            label: 'Nomor Handphone',
                            hint: 'Masukkan nomor handphone Anda',
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            inputFormatters: AppInputFormatters.phone(),
                            validator: AppValidators.compose([
                              AppValidators.required(
                                message: 'Nomor handphone belum diisi',
                              ),
                              AppValidators.phone(
                                message: 'Nomor handphone tidak valid',
                              ),
                            ]),
                          ),
                          const AppSpacer.md(),
                          AppTextField(
                            controller: _emailController,
                            errorText: fieldErrors['email'],
                            onChanged: (_) => _clearServerError('email'),
                            label: 'Email',
                            hint: 'Email (contoh: email@gmail.com)',
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            validator: AppValidators.compose([
                              AppValidators.required(message: 'Email belum diisi'),
                              AppValidators.email(message: 'Format email tidak valid'),
                            ]),
                          ),
                          const AppSpacer.md(),
                          AppPasswordField(
                            controller: _passwordController,
                            errorText: fieldErrors['password'],
                            onChanged: (_) => _clearServerError('password'),
                            hint: 'Masukkan password Anda',
                            textInputAction: TextInputAction.next,
                            validator: AppValidators.compose([
                              AppValidators.required(message: 'Password belum diisi'),
                              AppValidators.minLength(
                                8,
                                message: 'Password minimal 8 karakter',
                              ),
                            ]),
                          ),
                          const AppSpacer.md(),
                          AppPasswordField(
                            controller: _confirmPasswordController,
                            errorText: fieldErrors['password_confirmation'],
                            onChanged: (_) => _clearServerError('password_confirmation'),
                            label: 'Konfirmasi Password',
                            hint: 'Konfirmasi password Anda',
                            textInputAction: TextInputAction.done,
                            validator: AppValidators.compose([
                              AppValidators.required(
                                message: 'Konfirmasi password belum diisi',
                              ),
                              AppValidators.matchesOther(
                                () => _passwordController.text,
                                message: 'Password tidak sama',
                              ),
                            ]),
                          ),
                          const AppSpacer.lg(),
                          _TermsCheckbox(
                            value: _agreedToTerms,
                            onChanged: (v) {
                              setState(() {
                                _agreedToTerms = v ?? false;
                                if (_agreedToTerms) _showTermsError = false;
                              });
                              _clearServerError('terms_accepted');
                            },
                          ),
                          _FieldErrorText(
                            _showTermsError
                                ? 'Anda harus menyetujui Syarat & Ketentuan untuk melanjutkan'
                                : fieldErrors['terms_accepted'],
                          ),
                          const AppSpacer.xl(),
                          AppButton(
                            label: 'Daftar',
                            onPressed: isLoading ? null : _onSubmit,
                            isLoading: isLoading,
                            borderRadius: AppRadius.xl,
                          ),
                          const AppSpacer.lg(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const AppText(
                                'Sudah punya akun? ',
                                variant: AppTextVariant.titleMedium,
                              ),
                              const AppSpacer.sm(horizontal: true),
                              AppLinkText(
                                'Masuk',
                                variant: AppTextVariant.titleMedium,
                                color: AppColors.secondary500,
                                fontWeight: FontWeight.w700,
                                onTap: () => AppNavigator.go(AppRoutes.login),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const AppSpacer.xxl(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TermsCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?> onChanged;

  const _TermsCheckbox({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    const linkStyle = TextStyle(
      color: AppColors.secondary500,
      fontWeight: FontWeight.w700,
    );
    const bodyStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppColors.textPrimary,
      height: 1.3,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.xxs),
            ),
          ),
        ),
        const AppSpacer(10, horizontal: true),
        Expanded(
          child: AppRichText(
            children: [
              const TextSpan(
                text: 'Dengan mendaftar, saya menyetujui ',
                style: bodyStyle,
              ),
              TextSpan(
                text: 'Syarat &\nKetentuan',
                style: linkStyle,
                recognizer: TapGestureRecognizer()..onTap = () {},
              ),
              const TextSpan(text: ' dan ', style: bodyStyle),
              TextSpan(
                text: 'Kebijakan Privasi',
                style: linkStyle,
                recognizer: TapGestureRecognizer()..onTap = () {},
              ),
              const TextSpan(text: ' Mega Finance', style: bodyStyle),
            ],
          ),
        ),
      ],
    );
  }
}

/// Teks error di bawah input non-TextField (mis. checkbox) dengan gaya yang
/// sama seperti `errorText` pada `AppTextField`.
class _FieldErrorText extends StatelessWidget {
  final String? message;

  const _FieldErrorText(this.message);

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null || text.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final base = theme.inputDecorationTheme.errorStyle ?? theme.textTheme.bodySmall;
    final style = base?.copyWith(color: base.color ?? theme.colorScheme.error);

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacings.xs),
      child: Text(text, style: style),
    );
  }
}
