import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/firebase/notification_service.dart';
import 'package:emas/core/utils/app_logger.dart';

// ─── Events ───────────────────────────────────────────────────────────────────

sealed class NotificationEvent {}

class NotificationStartListening extends NotificationEvent {}

class NotificationReceived extends NotificationEvent {
  final AppNotificationPayload payload;

  NotificationReceived(this.payload);
}

class NotificationTapped extends NotificationEvent {
  final AppNotificationPayload payload;

  NotificationTapped(this.payload);
}

// ─── State ────────────────────────────────────────────────────────────────────

/// Event push terakhir. Sengaja **tidak** menyimpan daftar / jumlah belum
/// dibaca: sumbernya server (`GET /notifications`). Widget memakai
/// [receivedCount] untuk tahu ada push baru, lalu memuat ulang dari server.
class NotificationState {
  /// Bertambah setiap push diterima saat aplikasi terbuka.
  final int receivedCount;
  final AppNotificationPayload? lastReceived;
  final AppNotificationPayload? lastTapped;

  const NotificationState({this.receivedCount = 0, this.lastReceived, this.lastTapped});
}

/// Meneruskan event push (masuk saat foreground / di-tap) dari
/// [NotificationService] ke widget. Bloc karena subscribe ke stream.
@injectable
class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationService _notificationService;

  StreamSubscription<AppNotificationPayload>? _foregroundSub;
  StreamSubscription<AppNotificationPayload>? _tapSub;

  NotificationBloc(this._notificationService) : super(const NotificationState()) {
    on<NotificationStartListening>(_onStartListening);
    on<NotificationReceived>(
      (event, emit) => emit(NotificationState(
        receivedCount: state.receivedCount + 1,
        lastReceived: event.payload,
        lastTapped: state.lastTapped,
      )),
    );
    on<NotificationTapped>(
      (event, emit) => emit(NotificationState(
        receivedCount: state.receivedCount,
        lastReceived: state.lastReceived,
        lastTapped: event.payload,
      )),
    );
  }

  Future<void> _onStartListening(NotificationStartListening event, Emitter<NotificationState> emit) async {
    await _foregroundSub?.cancel();
    await _tapSub?.cancel();

    _foregroundSub = _notificationService.onForegroundMessage.listen((payload) {
      AppLogger.d('NotificationBloc: foreground received: $payload', tag: 'NotifBloc');
      add(NotificationReceived(payload));
    });
    _tapSub = _notificationService.onNotificationTap.listen((payload) {
      AppLogger.d('NotificationBloc: notification tapped: $payload', tag: 'NotifBloc');
      add(NotificationTapped(payload));
    });
  }

  @override
  Future<void> close() async {
    await _foregroundSub?.cancel();
    await _tapSub?.cancel();
    return super.close();
  }
}
