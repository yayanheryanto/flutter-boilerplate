import 'dart:async';

import 'package:emas/core/constants/images.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/firebase/notification_service.dart';
import 'package:emas/features/inbox/presentation/push/push_device_registrar.dart';
import 'package:emas/features/npl/presentation/layouts/buy_npl_layout.dart';
import 'package:emas/features/profile/presentation/layouts/profile_layout.dart';
import 'package:emas/features/transaction/presentation/layouts/transaction_layout.dart';
import 'package:emas/features/auction/presentation/pages/join_auction_page.dart';
import 'package:emas/features/dashboard/presentation/layouts/dashboard_layout.dart';
import 'package:emas/features/dashboard/presentation/bloc/auction_schedule/auction_schedule_cubit.dart';
import 'package:emas/features/dashboard/presentation/bloc/dashboard/dashboard_cubit.dart';
import 'package:emas/features/promo/presentation/bloc/promo_list/promo_list_cubit.dart';
import 'package:emas/features/article/presentation/bloc/article_list/article_list_cubit.dart';
import 'package:emas/features/article/presentation/widgets/article_section.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/design_system.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sizer/sizer.dart';

class DashboardPage extends StatelessWidget {
  /// Tab bawah yang terbuka pertama (0 = Beranda, 1 = NPL, …).
  final int initialTab;

  /// Sub-tab awal di tab NPL (Tagihan / NPL Aktif).
  final NplTab nplTab;

  const DashboardPage({super.key, this.initialTab = 0, this.nplTab = NplTab.bills});

  /// Query `tab` di `/dashboard` → index tab bawah: `npl`, `transaction`.
  static int tabFromQuery(String? value) => switch (value) {
        'npl' => 1,
        'transaction' => 3,
        _ => 0,
      };

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DashboardCubit>(
          create: (_) {
            final cubit = getIt<DashboardCubit>();
            if (initialTab != 0) cubit.changeTab(initialTab);
            unawaited(cubit.loadAccountStatus());
            return cubit;
          },
        ),
        // Di level halaman (bukan di carousel) agar pull-to-refresh tab
        // Beranda juga bisa memuat ulang promo.
        BlocProvider<PromoListCubit>(
          create: (_) {
            final cubit = getIt<PromoListCubit>();
            unawaited(cubit.load());
            return cubit;
          },
        ),
        BlocProvider<ArticleListCubit>(
          create: (_) {
            final cubit = getIt<ArticleListCubit>();
            unawaited(cubit.load(perPage: ArticleSection.dashboardLimit));
            return cubit;
          },
        ),
        BlocProvider<AuctionScheduleCubit>(
          create: (_) {
            final cubit = getIt<AuctionScheduleCubit>();
            unawaited(cubit.load());
            return cubit;
          },
        ),
      ],
      child: _DashboardView(nplTab: nplTab),
    );
  }
}

class _DashboardView extends StatefulWidget {
  final NplTab nplTab;

  const _DashboardView({required this.nplTab});

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  /// Kembali dari background → muat ulang status verifikasi (mungkin sudah
  /// berubah selama aplikasi tidak aktif).
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(context.read<DashboardCubit>().loadAccountStatus()),
    );
    // Dashboard = halaman pertama setelah login / buka aplikasi dengan sesi:
    // sambungkan token push ke akun, lalu buka notifikasi yang meluncurkan
    // aplikasi (bila ada).
    unawaited(getIt<PushDeviceRegistrar>().register());
    WidgetsBinding.instance.addPostFrameCallback((_) => _openLaunchNotification());
  }

  void _openLaunchNotification() {
    final payload = getIt<NotificationService>().takeLaunchNotification();
    if (payload == null || !mounted) return;
    final id = payload.notificationId;
    unawaited(context.push(id == null ? AppRoutes.notifications : AppRoutes.notificationDetailPath(id)));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Pull-to-refresh tab Beranda: muat ulang status akun, promo, artikel & jadwal lelang
  /// dan tunggu semuanya selesai agar indikator refresh berhenti tepat waktu.
  Future<void> _refreshHome() async {
    await Future.wait([
      context.read<DashboardCubit>().loadAccountStatus(),
      context.read<PromoListCubit>().load(),
      context.read<ArticleListCubit>().load(perPage: ArticleSection.dashboardLimit),
      context.read<AuctionScheduleCubit>().load(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        // Tombol back HP di tab selain Beranda → kembali ke Beranda dulu,
        // baru keluar aplikasi bila sudah di Beranda.
        return PopScope(
          canPop: state.navigationIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              context.read<DashboardCubit>().changeTab(0);
            }
          },
          child: _buildScaffold(context, state),
        );
      },
    );
  }

  Widget _buildScaffold(BuildContext context, DashboardState state) {
    return AppScaffoldWrapper(
      backgroundColor: Colors.white,
      body: _buildBody(context, state),
      floatingActionButton: _CenterFAB(
        selected: state.navigationIndex == 2,
        onTap: () {
          context.read<DashboardCubit>().changeTab(2);
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _DashboardBottomNav(
        currentIndex: state.navigationIndex,
        onTap: (index) {
          if (index == 2) return;

          context.read<DashboardCubit>().changeTab(index);
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    DashboardState state,
  ) {
    return IndexedStack(
      index: state.navigationIndex,
      children: [
        DashboardLayout(onRefresh: _refreshHome),
        BuyNPLLayout(initialTab: widget.nplTab),
        const JoinAuctionPage(),
        const TransactionLayout(),
        const ProfileLayout(),
      ],
    );
  }
}

// ─── Bottom Navigation ────────────────────────────────────────────────────────

class _DashboardBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _DashboardBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              _NavItem(
                svgOutline: Images.homeIcon,
                svgFilled: Images.homeIcon,
                label: 'Beranda',
                index: 0,
                currentIndex: currentIndex,
                onTap: onTap,
              ),
              _NavItem(
                svgOutline: Images.nplIcon,
                svgFilled: Images.nplIcon,
                label: 'Beli NPL',
                index: 1,
                currentIndex: currentIndex,
                onTap: onTap,
              ),

              // Gap tengah untuk FAB + label
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppSpacer(28),
                    AppText(
                      'Ikut Lelang',
                      fontSize: 10,
                      color: currentIndex == 2 ? AppColors.primary500 : Colors.grey.shade400,
                      fontWeight: currentIndex == 2 ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ],
                ),
              ),

              _NavItem(
                svgOutline: Images.transactionIcon,
                svgFilled: Images.transactionIcon,
                label: 'Transaksi',
                index: 3,
                currentIndex: currentIndex,
                onTap: onTap,
              ),
              _NavItem(
                svgOutline: Images.profileIcon,
                svgFilled: Images.profileIcon,
                label: 'Profil',
                index: 4,
                currentIndex: currentIndex,
                onTap: onTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Nav Item ─────────────────────────────────────────────────────────────────

class _NavItem extends StatelessWidget {
  final String svgOutline;
  final String svgFilled;
  final String label;
  final int index;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _NavItem({
    required this.svgOutline,
    required this.svgFilled,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = currentIndex == index;
    final color = isSelected ? AppColors.primary500 : Colors.grey.shade400;

    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        child: Column(
          children: [
            // Active indicator bar di atas
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 4,
              width: isSelected ? 15.w : 0,
              decoration: BoxDecoration(
                color: AppColors.blue100,
                borderRadius: BorderRadius.circular(AppRadius.xxs),
              ),
            ),
            const Spacer(),
            SvgPicture.asset(
              isSelected ? svgFilled : svgOutline,
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            const AppSpacer.xxs(),
            AppText(
              label,
              fontSize: 10,
              color: color,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

// ─── Center FAB ───────────────────────────────────────────────────────────────

class _CenterFAB extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;

  const _CenterFAB({required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.primary500,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary500.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: SvgPicture.asset(
            Images.gavelIcon,
          ),
        ),
      ),
    );
  }
}
