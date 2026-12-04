import 'package:go_router/go_router.dart';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/features/kyc/domain/entities/account_type.dart';
import 'package:emas/features/kyc/presentation/kyc_navigation.dart';
import 'package:emas/features/kyc/presentation/pages/account_processed_page.dart';
import 'package:emas/features/kyc/presentation/pages/address_verification_page.dart';
import 'package:emas/features/kyc/presentation/pages/bank_verification_page.dart';
import 'package:emas/features/kyc/presentation/pages/camera_pick_page.dart';
import 'package:emas/features/kyc/presentation/pages/confirmation_verification_page.dart';
import 'package:emas/features/kyc/presentation/pages/id_card_guide_page.dart';
import 'package:emas/features/kyc/presentation/pages/id_card_verification_page.dart';
import 'package:emas/features/kyc/presentation/pages/ktp_camera_page.dart';
import 'package:emas/features/kyc/presentation/pages/tax_id_verification_page.dart';
import 'package:emas/features/profile/domain/entities/profile_settings.dart';

/// Tanpa `extra` → akun personal (alur verifikasi dimulai dari panduan KTP).
/// Mode ubah profil (`extra: UserProfile`) → jenis akun dari data profil.
AccountType _accountTypeOf(GoRouterState state) => switch (state.extra) {
      final AccountType type => type,
      final UserProfile profile when profile.profile?.registeredAs == 'Perusahaan' => AccountType.company,
      _ => AccountType.personal,
    };

/// Route alur verifikasi akun (KYC). Digabungkan oleh `AppRouter`.
final List<RouteBase> kycRoutes = [
  GoRoute(
    path: AppRoutes.idCardGuide,
    name: 'id-card-guide',
    builder: (context, state) => IdCardGuidePage(accountType: _accountTypeOf(state)),
  ),
  GoRoute(
    path: AppRoutes.idCardVerification,
    name: 'id-card-verification',
    builder: (context, state) => IdCardVerificationPage(
      accountType: _accountTypeOf(state),
      editProfile: KycProfileEdit.of(state),
    ),
  ),
  GoRoute(
    path: AppRoutes.taxIdVerification,
    name: 'tax-id-verification',
    builder: (context, state) => TaxIdVerificationPage(accountType: _accountTypeOf(state)),
  ),
  GoRoute(
    path: AppRoutes.confirmationVerification,
    name: 'confirmation-verification',
    builder: (context, state) => const ConfirmationVerificationPage(),
  ),
  GoRoute(
    path: AppRoutes.ktpCamera,
    name: 'ktp-camera',
    builder: (context, state) => const KtpCameraPage(),
  ),
  GoRoute(
    path: AppRoutes.cameraPick,
    name: 'camera-pick',
    builder: (context, state) => const CameraPickPage(),
  ),
  GoRoute(
    path: AppRoutes.addressVerification,
    name: 'address-verification',
    builder: (context, state) => AddressVerificationPage(editProfile: KycProfileEdit.of(state)),
  ),
  GoRoute(
    path: AppRoutes.bankVerification,
    name: 'bank-verification',
    builder: (context, state) => BankVerificationPage(editProfile: KycProfileEdit.of(state)),
  ),
  GoRoute(
    path: AppRoutes.accountProcessed,
    name: 'account-processed',
    builder: (context, state) => const AccountProcessedPage(),
  ),
];
