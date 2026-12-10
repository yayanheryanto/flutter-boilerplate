import 'package:go_router/go_router.dart';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/features/auction/presentation/routes/auction_routes.dart';
import 'package:emas/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:emas/features/npl/presentation/layouts/buy_npl_layout.dart';

/// Route shell dashboard. Child route kategori disediakan fitur auction.
final List<RouteBase> dashboardRoutes = [
  GoRoute(
    path: AppRoutes.dashboard,
    name: 'dashboard',
    // ?tab=npl&npl_tab=active → buka tab NPL, sub-tab NPL Aktif.
    builder: (context, state) => DashboardPage(
      initialTab: DashboardPage.tabFromQuery(state.uri.queryParameters['tab']),
      nplTab: NplTab.fromQuery(state.uri.queryParameters['npl_tab']),
    ),
    routes: [auctionCategoryRoute],
  ),
];
