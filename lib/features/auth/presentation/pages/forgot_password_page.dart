import 'dart:async';

import 'package:emas/core/di/injection.dart';
import 'package:emas/core/utils/app_form_utils.dart';
import 'package:emas/features/auth/presentation/bloc/forgot_password/forgot_password_cubit.dart';
import 'package:emas/features/auth/domain/entities/otp_purpose.dart';
import 'package:emas/features/auth/presentation/models/otp_page_args.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_strings.dart';
import 'package:emas/core/responsive/responsive_context_extension.dart';
import 'package:emas/core/utils/navigation_extension.dart';

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ForgotPasswordCubit>(),
      child: const _ForgotPasswordPageContent(),
    );
  }
}

class _ForgotPasswordPageContent extends StatefulWidget {
  const _ForgotPasswordPageContent();

  @override
  State<_ForgotPasswordPageContent> createState() => _ForgotPasswordPageContentState();
}

class _ForgotPasswordPageContentState extends State<_ForgotPasswordPageContent>
    with AppFormMixin<_ForgotPasswordPageContent> {
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!validateForm()) return;
    FocusScope.of(context).unfocus();
    unawaited(context.read<ForgotPasswordCubit>().submit(_phoneController.text.trim()));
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppSpacer.md(),
            Expanded(
              child: BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
                listener: (context, state) {
                  switch (state) {
                    case ForgotPasswordFailure(:final message):
                      unawaited(AppErrorDialog.show(context, message: message));
                    case ForgotPasswordOtpSent(:final phone, :final challenge):
                      // OTP sudah di-request di sini → OtpBloc tidak
                      // me-request lagi karena verificationId terisi.
                      unawaited(context.push(
                        AppRoutes.otp,
                        extra: OtpPageArgs(
                          purpose: OtpPurpose.forgotPassword,
                          destination: challenge.maskedDestination.isNotEmpty
                              ? challenge.maskedDestination
                              : phone,
                          verificationId: challenge.verificationId,
                          resendCooldown: challenge.resendCooldown,
                        ).toExtra(),
                      ));
                    case ForgotPasswordIdle():
                    case ForgotPasswordSubmitting():
                      break;
                  }
                },
                builder: (context, state) => _FormView(
                  phoneController: _phoneController,
                  formKey: formKey,
                  isLoading: state is ForgotPasswordSubmitting,
                  onSubmit: _onSubmit,
                ),
              ),
            ),
            const AppSpacer(40),
          ],
        ),
      ),
    );
  }
}

// ─── Form View ────────────────────────────────────────────────────────────────

class _FormView extends StatelessWidget {
  final TextEditingController phoneController;
  final GlobalKey<FormState> formKey;
  final bool isLoading;
  final VoidCallback onSubmit;

  const _FormView({
    required this.phoneController,
    required this.formKey,
    required this.isLoading,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.responsive(mobile: 20.0, tablet: 48.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppText(
              AppStrings.forgotPassword,
              variant: AppTextVariant.headlineLarge,
              color: AppColors.secondary500,
              fontWeight: FontWeight.w800,
            ),
            const AppSpacer(12),
            const AppText(
              AppStrings.forgotPasswordDescription,
              variant: AppTextVariant.titleSmall,
            ),
            const AppSpacer.lg(),
            AppTextField(
              controller: phoneController,
              label: AppStrings.phone,
              hint: AppStrings.phoneHint,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              inputFormatters: AppInputFormatters.phone(),
              onSubmitted: (_) => onSubmit(),
              validator: AppValidators.compose([
                AppValidators.required(
                  message: AppStrings.phoneRequired,
                ),
                AppValidators.phone(
                  message: AppStrings.invalidPhone,
                ),
              ]),
            ),
            const AppSpacer.xxxl(),
            AppButton(
              label: AppStrings.next,
              onPressed: onSubmit,
              isLoading: isLoading,
              borderRadius: AppRadius.xl,
            ),
          ],
        ),
      ),
    );
  }
}
