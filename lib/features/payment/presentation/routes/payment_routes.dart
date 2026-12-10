import 'package:go_router/go_router.dart';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/features/payment/presentation/pages/payment_guide_page.dart';
import 'package:emas/features/payment/domain/entities/payment.dart';
import 'package:emas/features/payment/presentation/pages/payment_page.dart';
import 'package:emas/features/payment/presentation/pages/payment_success_page.dart';

/// Route fitur pembayaran. Digabungkan oleh `AppRouter`.
final List<RouteBase> paymentRoutes = [
  GoRoute(
    path: AppRoutes.payment,
    name: 'payment',
    builder: (context, state) => const PaymentPage(),
  ),
  GoRoute(
    path: AppRoutes.paymentGuide,
    name: 'payment-guide',
    // ?payment_id=… → mode tagihan (lihat PaymentGuidePage).
    builder: (context, state) => PaymentGuidePage(paymentId: state.uri.queryParameters['payment_id']),
  ),
  GoRoute(
    path: AppRoutes.paymentSuccess,
    name: 'payment-success',
    // ?type={reference.type} — npl_order / auction_settlement / …
    builder: (context, state) => PaymentSuccessPage(
      type: PaymentReferenceType.fromApi(state.uri.queryParameters['type']),
    ),
  ),
];
