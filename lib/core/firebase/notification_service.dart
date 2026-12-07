import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:emas/core/config/app_config.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/utils/app_logger.dart';
import 'package:emas/core/utils/navigator_key.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';

// ignore_for_file: unreachable_from_main

// ─── Notification Payload Model ───────────────────────────────────────────────

/// Isi push notification (FCM). Daftar notifikasi tetap diambil dari
/// `GET /notifications`; push hanya "bel" + jalan pintas ke detailnya.
///
/// `data` dari backend:
/// ```json
/// { "notification_id": "notif-2", "type": "auction_won", "unread_count": "3" }
/// ```
class AppNotificationPayload {
  final String? title;
  final String? body;
  final String? imageUrl;

  /// Id notifikasi inbox (`notification_id`) → halaman detail notifikasi.
  final String? notificationId;

  /// `auction_schedule` | `auction_won` | `auction_lost` | `deposit_refund`.
  final String? type;

  /// Jumlah belum dibaca terbaru (`unread_count`), opsional.
  final int? unreadCount;

  /// Semua data mentah dari FCM [RemoteMessage.data].
  final Map<String, dynamic> rawData;

  const AppNotificationPayload({
    this.title,
    this.body,
    this.imageUrl,
    this.notificationId,
    this.type,
    this.unreadCount,
    required this.rawData,
  });

  /// Dari `data` FCM (juga dipakai untuk payload local notification).
  factory AppNotificationPayload.fromData(Map<String, dynamic> data, {String? title, String? body, String? imageUrl}) {
    String? str(String key) {
      final v = data[key]?.toString().trim();
      return v == null || v.isEmpty ? null : v;
    }

    return AppNotificationPayload(
      title: title ?? str('title'),
      body: body ?? str('body'),
      imageUrl: imageUrl ?? str('image'),
      notificationId: str('notification_id'),
      type: str('type'),
      unreadCount: int.tryParse(str('unread_count') ?? ''),
      rawData: data,
    );
  }

  factory AppNotificationPayload.fromMessage(RemoteMessage message) => AppNotificationPayload.fromData(
        message.data,
        title: message.notification?.title,
        body: message.notification?.body,
        imageUrl: message.notification?.android?.imageUrl ?? message.notification?.apple?.imageUrl,
      );

  @override
  String toString() =>
      'AppNotificationPayload(title: $title, type: $type, notificationId: $notificationId, unreadCount: $unreadCount)';
}

class NotificationChannels {
  NotificationChannels._();

  static const general = AndroidNotificationChannel(
    'general_channel',
    'Umum',
    description: 'Notifikasi umum dari aplikasi',
  );

  static const auction = AndroidNotificationChannel(
    'auction_channel',
    'Lelang',
    description: 'Jadwal, hasil lelang, dan pengembalian deposit',
    importance: Importance.high,
  );

  static List<AndroidNotificationChannel> get all => [general, auction];

  static AndroidNotificationChannel fromType(String? type) => switch (type) {
        'auction_schedule' || 'auction_won' || 'auction_lost' || 'deposit_refund' => auction,
        _ => general,
      };
}

// ─── Abstract Interface ────────────────────────────────────────────────────────

abstract class NotificationService {
  Future<void> initialize();

  Future<String?> getToken();

  Future<void> subscribeToTopic(String topic);

  Future<void> unsubscribeFromTopic(String topic);

  Stream<AppNotificationPayload> get onNotificationTap;

  Stream<AppNotificationPayload> get onForegroundMessage;

  /// Token FCM baru (Firebase memperbarui token) → kirim ulang ke backend.
  Stream<String> get onTokenRefresh;

  /// Notifikasi yang membuka aplikasi dari kondisi tertutup (terminated).
  /// Tidak langsung dinavigasi karena sesi/login belum tentu siap; diambil
  /// sekali oleh halaman pertama setelah login (dashboard).
  AppNotificationPayload? takeLaunchNotification();

  void close();
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  AppLogger.i(
    'Background message: ${message.messageId} | '
    'title: ${message.notification?.title} | '
    'data: ${message.data}',
    tag: 'FCM-Background',
  );

  if (message.notification == null && message.data.isNotEmpty) {
    await _showLocalNotificationFromBackground(message);
  }
}

Future<void> _showLocalNotificationFromBackground(RemoteMessage message) async {
  final plugin = FlutterLocalNotificationsPlugin();
  const initSettings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(),
  );
  await plugin.initialize(settings: initSettings);

  final payload = AppNotificationPayload.fromMessage(message);
  final channel = NotificationChannels.fromType(payload.type);

  await plugin.show(
    id: message.hashCode,
    title: payload.title ?? 'Notifikasi Baru',
    body: payload.body,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        importance: channel.importance,
      ),
      iOS: const DarwinNotificationDetails(),
    ),
    payload: jsonEncode(message.data),
  );
}

@LazySingleton(as: NotificationService)
class AppNotificationService implements NotificationService {
  final FirebaseMessaging? _fcm;
  final FlutterLocalNotificationsPlugin _localPlugin;

  // Stream controllers
  final _tapController = StreamController<AppNotificationPayload>.broadcast();
  final _foregroundController = StreamController<AppNotificationPayload>.broadcast();
  final _tokenController = StreamController<String>.broadcast();

  static const _mockToken = 'mock-fcm-token';

  AppNotificationPayload? _launchNotification;

  AppNotificationService()
      : _fcm = AppConfig.isFirebaseEnabled ? FirebaseMessaging.instance : null,
        _localPlugin = FlutterLocalNotificationsPlugin();

  @override
  Stream<AppNotificationPayload> get onNotificationTap => _tapController.stream;

  @override
  Stream<AppNotificationPayload> get onForegroundMessage => _foregroundController.stream;

  @override
  Stream<String> get onTokenRefresh => _tokenController.stream;

  @override
  AppNotificationPayload? takeLaunchNotification() {
    final payload = _launchNotification;
    _launchNotification = null;
    return payload;
  }

  @override
  Future<void> initialize() async {
    if (!AppConfig.isFirebaseEnabled) {
      AppLogger.d('NotificationService: Firebase disabled (dev mode)', tag: 'FCM');
      return;
    }

    await Future.wait([
      _setupLocalNotifications(),
      _requestPermissions(),
    ]);

    _registerBackgroundHandler();
    _listenForeground();
    _listenNotificationTap();
    _listenTokenRefresh();
    await _checkInitialMessage();

    AppLogger.i('NotificationService initialized', tag: 'FCM');
  }

  @override
  Future<String?> getToken() async {
    // Firebase nonaktif (dev) tapi memakai mock → token palsu agar alur
    // `POST /devices` tetap bisa dicoba. Tidak pernah dipakai ke backend asli.
    if (_fcm == null) return AppConfig.useMock ? _mockToken : null;

    try {
      // Masih memakai FCM registration token (backend mengirim ke token ini).
      // Migrasi ke register()/onRegistered = Firebase Installation ID; perlu
      // perubahan backend, jadi belum dilakukan.
      // ignore: deprecated_member_use
      final token = await _fcm.getToken();
      AppLogger.d('FCM Token: $token', tag: 'FCM');
      return token;
    } catch (e, st) {
      AppLogger.e('Failed to get FCM token', tag: 'FCM', error: e, stackTrace: st);
      return null;
    }
  }

  @override
  Future<void> subscribeToTopic(String topic) async {
    await _fcm?.subscribeToTopic(topic);
    AppLogger.d('Subscribed to topic: $topic', tag: 'FCM');
  }

  @override
  Future<void> unsubscribeFromTopic(String topic) async {
    await _fcm?.unsubscribeFromTopic(topic);
    AppLogger.d('Unsubscribed from topic: $topic', tag: 'FCM');
  }

  Future<void> _setupLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _localPlugin.initialize(
      settings: const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: _onLocalNotificationTapped,
      onDidReceiveBackgroundNotificationResponse: _onBackgroundLocalNotificationTapped,
    );

    if (Platform.isAndroid) {
      final androidPlugin = _localPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      for (final channel in NotificationChannels.all) {
        await androidPlugin?.createNotificationChannel(channel);
      }
    }
  }

  Future<void> _requestPermissions() async {
    if (_fcm == null) return;

    // iOS + Android 13+
    final settings = await _fcm.requestPermission();

    AppLogger.i(
      'Notification permission: ${settings.authorizationStatus}',
      tag: 'FCM',
    );

    // Android 13+ tambahan: izin POST_NOTIFICATIONS
    if (Platform.isAndroid) {
      await _localPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    }
  }

  void _registerBackgroundHandler() {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  void _listenForeground() {
    FirebaseMessaging.onMessage.listen((message) async {
      AppLogger.d(
        'Foreground message: ${message.messageId} | '
        'title: ${message.notification?.title}',
        tag: 'FCM-Foreground',
      );

      final payload = AppNotificationPayload.fromMessage(message);
      _foregroundController.add(payload);

      // Tampilkan sebagai local notification
      await _showLocalNotification(message);
    });
  }

  void _listenTokenRefresh() {
    // ignore: deprecated_member_use
    _fcm?.onTokenRefresh.listen((token) {
      AppLogger.d('FCM token refreshed', tag: 'FCM');
      _tokenController.add(token);
    });
  }

  void _listenNotificationTap() {
    FirebaseMessaging.onMessageOpenedApp.listen((message) async {
      AppLogger.d(
        'Notification tapped (background→foreground): ${message.messageId}',
        tag: 'FCM-Tap',
      );
      final payload = AppNotificationPayload.fromMessage(message);
      _tapController.add(payload);
      await _navigateFromPayload(payload);
    });
  }

  /// Terminated: app di-launch dari notif tap
  Future<void> _checkInitialMessage() async {
    final initialMessage = await _fcm?.getInitialMessage();
    if (initialMessage != null) {
      AppLogger.d(
        'App launched from notification: ${initialMessage.messageId}',
        tag: 'FCM-Launch',
      );
      _launchNotification = AppNotificationPayload.fromMessage(initialMessage);
    }
  }

  // ── Private: Local Notifications ───────────────────────────────────────────

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final payload = AppNotificationPayload.fromMessage(message);
    final channel = NotificationChannels.fromType(payload.type);

    await _localPlugin.show(
      id: message.hashCode,
      title: payload.title ?? 'Notifikasi Baru',
      body: payload.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: channel.importance,
          enableVibration: channel.enableVibration,
          playSound: channel.playSound,
          styleInformation: payload.imageUrl != null
              ? BigPictureStyleInformation(
                  FilePathAndroidBitmap(payload.imageUrl!),
                  hideExpandedLargeIcon: true,
                )
              : null,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: channel.playSound,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  /// Callback saat local notification di-tap (foreground & background)
  Future<void> _onLocalNotificationTapped(NotificationResponse response) async {
    AppLogger.d(
      'Local notification tapped: ${response.id} | payload: ${response.payload}',
      tag: 'FCM-LocalTap',
    );

    if (response.payload == null) return;

    try {
      final data = jsonDecode(response.payload!) as Map<String, dynamic>;
      final payload = AppNotificationPayload.fromData(data);
      _tapController.add(payload);
      await _navigateFromPayload(payload);
    } catch (e) {
      AppLogger.e('Failed to parse local notification payload', error: e, tag: 'FCM');
    }
  }

  /// Tap notifikasi → detail notifikasi (atau daftar bila tanpa id). Detail
  /// memuat `GET /notifications/{id}` dan menandai notifikasi dibaca.
  Future<void> _navigateFromPayload(AppNotificationPayload payload) async {
    final id = payload.notificationId;
    final route = id == null ? AppRoutes.notifications : AppRoutes.notificationDetailPath(id);
    AppLogger.i('Navigating to: $route', tag: 'FCM');
    await AppNavigator.push<void>(route);
  }

  @override
  Future<void> close() async {
    await _tapController.close();
    await _foregroundController.close();
    await _tokenController.close();
  }
}

@pragma('vm:entry-point')
void _onBackgroundLocalNotificationTapped(NotificationResponse response) {
  AppLogger.d(
    'Background local notification tapped: ${response.id}',
    tag: 'FCM-BgLocalTap',
  );
}
