import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/features/auth/presentation/pages/change_password_page.dart';
import 'package:emas/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:emas/features/auth/presentation/pages/login_page.dart';
import 'package:emas/features/auth/presentation/pages/otp_page.dart';
import 'package:emas/features/auth/presentation/pages/register_page.dart';
import 'package:emas/features/auth/presentation/pages/verify_old_password_page.dart';
import 'package:emas/features/auth/presentation/models/otp_page_args.dart';

/// Route fitur auth. Digabungkan oleh `AppRouter` di `lib/app/router/`.
final List<RouteBase> authRoutes = [
  GoRoute(
    path: AppRoutes.login,
    name: 'login',
    // `extra` int (dari OTP register) → key baru agar form login kosong.
    builder: (context, state) => LoginPage(key: state.extra is int ? ValueKey(state.extra) : null),
  ),
  GoRoute(
    path: AppRoutes.register,
    name: 'register',
    builder: (context, state) => const RegisterPage(),
  ),
  GoRoute(
    path: AppRoutes.forgotPassword,
    name: 'forgot-password',
    builder: (context, state) => const ForgotPasswordPage(),
  ),
  GoRoute(
    path: AppRoutes.otp,
    name: 'otp',
    builder: (context, state) => OtpPage(args: OtpPageArgs.fromExtra(state.extra)),
  ),
  GoRoute(
    path: AppRoutes.changePassword,
    name: 'change-password',
    builder: (context, state) {
      final extra = state.extra;
      return ChangePasswordPage(
        // Diisi alur lupa password; kosong untuk ganti password dari profil.
        resetToken: extra is Map ? extra['resetToken'] as String? : null,
      );
    },
  ),
  GoRoute(
    path: AppRoutes.inputOldPassword,
    name: 'input-old-password',
    builder: (context, state) => const VerifyOldPasswordPage(),
  ),
];
