import 'package:go_router/go_router.dart';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/features/npl/domain/entities/npl_cart_item.dart';
import 'package:emas/features/npl/domain/entities/npl_order.dart';
import 'package:emas/features/npl/presentation/pages/buy_npl_confirmation_page.dart';
import 'package:emas/features/npl/presentation/pages/buy_npl_detail_page.dart';
import 'package:emas/features/npl/presentation/pages/buy_npl_page.dart';
import 'package:emas/features/npl/presentation/pages/buy_npl_success_page.dart';

/// Route fitur pembelian NPL. Digabungkan oleh `AppRouter`.
final List<RouteBase> nplRoutes = [
  GoRoute(
    path: AppRoutes.buyNpl,
    name: 'buy-npl',
    builder: (context, state) => const BuyNplPage(),
  ),
  GoRoute(
    path: AppRoutes.buyNplDetail,
    name: 'buy-npl-detail',
    // extra = keranjang (List<NplCartItem>) dari halaman Beli NPL.
    builder: (context, state) => BuyNplDetailPage(items: state.extra as List<NplCartItem>? ?? const []),
  ),
  GoRoute(
    path: AppRoutes.buyNplConfirmation,
    name: 'buy-npl-confirmation',
    // extra = keranjang (List<NplCartItem>).
    builder: (context, state) => BuyNplConfirmationPage(items: state.extra as List<NplCartItem>? ?? const []),
  ),
  GoRoute(
    path: AppRoutes.buyNplSuccess,
    name: 'buy-npl-success',
    // extra = NplOrder hasil pembayaran.
    builder: (context, state) => BuyNplSuccessPage(order: state.extra! as NplOrder),
  ),
];
