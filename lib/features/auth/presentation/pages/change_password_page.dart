import 'dart:async';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/responsive/responsive_context_extension.dart';
import 'package:emas/core/utils/app_form_utils.dart';
import 'package:emas/features/auth/presentation/bloc/reset_password/reset_password_cubit.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Form password baru.
///
/// - Dari lupa password: [resetToken] terisi → `POST /auth/password/reset`,
///   lalu kembali ke login.
/// - Dari profil (ganti password): [resetToken] kosong; endpoint belum ada.
class ChangePasswordPage extends StatelessWidget {
  final String? resetToken;

  const ChangePasswordPage({super.key, this.resetToken});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ResetPasswordCubit>(),
      child: _ChangePasswordPageContent(resetToken: resetToken),
    );
  }
}

class _ChangePasswordPageContent extends StatefulWidget {
  final String? resetToken;

  const _ChangePasswordPageContent({required this.resetToken});

  @override
  State<_ChangePasswordPageContent> createState() => _ChangePasswordPageContentState();
}

class _ChangePasswordPageContentState extends State<_ChangePasswordPageContent>
    with AppFormMixin<_ChangePasswordPageContent> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!validateForm()) return;
    FocusScope.of(context).unfocus();

    final resetToken = widget.resetToken;
    if (resetToken == null) {
      // TODO(api): kirim password baru ke endpoint ganti password (profil).
      AppSnackbar.success(context, 'Password berhasil diubah');
      context.go(AppRoutes.dashboard);
      return;
    }

    unawaited(
      context.read<ResetPasswordCubit>().submit(
        resetToken: resetToken,
        password: _passwordController.text,
        passwordConfirmation: _confirmPasswordController.text,
      ),
    );
  }

  void _onStateChanged(BuildContext context, ResetPasswordState state) {
    switch (state) {
      case ResetPasswordSuccess():
        AppSnackbar.success(context, 'Password berhasil diubah, silakan masuk dengan password baru');
        context.go(AppRoutes.login);
      case ResetPasswordFailure(:final message, :final tokenExpired):
        unawaited(
          AppErrorDialog.show(context, message: message).then((_) {
            // Token hangus → ulangi dari input nomor HP.
            if (tokenExpired && context.mounted) context.go(AppRoutes.forgotPassword);
          }),
        );
      case ResetPasswordIdle():
      case ResetPasswordSubmitting():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffoldWrapper(
      backgroundColor: AppColors.white,
      appBar: const AppPageBar(),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppSpacer.md(),
              BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
                listener: _onStateChanged,
                builder: (context, state) {
                  return Form(
                    key: formKey,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.responsive(
                          mobile: AppSpacings.lg,
                          tablet: AppSpacings.xxl,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AppText(
                            'Ubah Password',
                            variant: AppTextVariant.headlineLarge,
                            color: AppColors.primary500,
                            fontWeight: FontWeight.w800,
                          ),
                          const AppSpacer.md(),
                          const AppText(
                            'Masukan Password Baru',
                            variant: AppTextVariant.titleMedium,
                          ),
                          const AppSpacer.lg(),
                          AppPasswordField(
                            controller: _passwordController,
                            hint: 'Masukkan password baru',
                            textInputAction: TextInputAction.next,
                            validator: AppValidators.compose([
                              AppValidators.required(
                                message: 'Password belum diisi',
                              ),
                              AppValidators.strongPassword(),
                            ]),
                          ),
                          const AppSpacer.md(),
                          AppPasswordField(
                            controller: _confirmPasswordController,
                            label: 'Konfirmasi Password',
                            hint: 'Masukkan password baru',
                            textInputAction: TextInputAction.done,
                            validator: AppValidators.compose([
                              AppValidators.required(
                                message: 'Konfirmasi password belum diisi',
                              ),
                              AppValidators.strongPassword(),
                              AppValidators.matchesOther(
                                () => _passwordController.text,
                                message: 'Password tidak sama',
                              ),
                            ]),
                          ),
                          const AppSpacer.xxxl(),
                          AppButton(
                            label: 'Lanjutkan',
                            onPressed: _onSubmit,
                            isLoading: state is ResetPasswordSubmitting,
                            borderRadius: 25,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const AppSpacer.xxxl(),
            ],
          ),
        ),
      ),
    );
  }
}
