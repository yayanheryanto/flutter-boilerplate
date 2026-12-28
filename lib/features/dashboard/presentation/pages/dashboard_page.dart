import 'dart:async';

import 'package:emas/core/constants/images.dart';
import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/core/firebase/notification_service.dart';
import 'package:emas/features/inbox/presentation/push/push_device_registrar.dart';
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

class DashboardPage extends StatelessWidget {
  /// Tab bawah yang terbuka pertama: 0 = Beranda, 1 = Ikut Lelang,
  /// 2 = Transaksi, 3 = Profil. Menu NPL sedang disembunyikan
  /// (`BuyNPLLayout`).
  final int initialTab;

  const DashboardPage({super.key, this.initialTab = 0});

  /// Query `tab` di `/dashboard` → index tab bawah: `auction`, `transaction`.
  static int tabFromQuery(String? value) => switch (value) {
        'auction' => 1,
        'transaction' => 2,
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
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatefulWidget {
  const _DashboardView();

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
      bottomNavigationBar: _DashboardBottomNav(
        currentIndex: state.navigationIndex,
        onTap: context.read<DashboardCubit>().changeTab,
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
        const JoinAuctionPage(),
        const TransactionLayout(),
        const ProfileLayout(),
      ],
    );
  }
}

class _DashboardBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _DashboardBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  /// Urutan = index tab di `_buildBody`.
  static final _items = [
    (icon: Images.homeIcon, label: 'Beranda'),
    (icon: Images.navGavelIcon, label: 'Ikut Lelang'),
    (icon: Images.transactionIcon, label: 'Transaksi'),
    (icon: Images.profileIcon, label: 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.vertical(top: Radius.circular(AppRadius.lg));

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              children: [
                for (final (index, item) in _items.indexed)
                  _NavItem(
                    icon: item.icon,
                    label: item.label,
                    isSelected: currentIndex == index,
                    onTap: () => onTap(index),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Terpilih: garis biru di tepi atas, ikon kuning, teks gelap.
class _NavItem extends StatelessWidget {
  static const _inactiveColor = Color(0xFFA1A1A1);

  final String icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        child: InkWell(
          onTap: onTap,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 4,
                width: isSelected ? 56 : 0,
                decoration: const BoxDecoration(
                  color: AppColors.secondary500,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(4)),
                ),
              ),
              const Spacer(),
              SvgPicture.asset(
                icon,
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(
                  isSelected ? AppColors.primary500 : _inactiveColor,
                  BlendMode.srcIn,
                ),
              ),
              const AppSpacer.xs(),
              AppText(
                label,
                fontSize: 11,
                maxLines: 1,
                color: isSelected ? AppColors.textPrimary : _inactiveColor,
                fontWeight: FontWeight.w500,
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
