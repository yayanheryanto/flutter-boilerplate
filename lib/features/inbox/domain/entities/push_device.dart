import 'package:equatable/equatable.dart';

/// Perangkat penerima push notification milik user yang login.
class PushDevice extends Equatable {
  /// ID instalasi aplikasi (sama dengan `device_id` saat login).
  final String deviceId;
  final String fcmToken;

  /// `android` | `ios`.
  final String platform;

  const PushDevice({required this.deviceId, required this.fcmToken, required this.platform});

  @override
  List<Object?> get props => [deviceId, fcmToken, platform];
}
