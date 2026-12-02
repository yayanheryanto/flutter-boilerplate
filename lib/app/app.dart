import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';

import 'package:emas/app/router/app_router.dart';
import 'package:emas/core/bloc/notification_bloc.dart';
import 'package:emas/core/config/app_config.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/inbox/presentation/bloc/inbox_unread_cubit.dart';
import 'package:emas/shared/theme/app_theme.dart';

/// Root widget aplikasi, dipakai bersama oleh `main.dart`, `main.dev.dart`, dan `main.stag.dart`.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final router = getIt<AppRouter>().router;

    return Sizer(
      builder: (context, orientation, deviceType) {
        return MultiBlocProvider(
          providers: [
            BlocProvider<NotificationBloc>(
              create: (_) => getIt<NotificationBloc>()..add(NotificationStartListening()),
            ),
            // Badge lonceng: jumlah notifikasi belum dibaca (inbox).
            BlocProvider<InboxUnreadCubit>(create: (_) => getIt<InboxUnreadCubit>()),
          ],
          child: MaterialApp.router(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            routerConfig: router,
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.noScaling,
                ),
                child: child!,
              );
            },
          ),
        );
      },
    );
  }
}
