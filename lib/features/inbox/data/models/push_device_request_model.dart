import 'package:emas/features/inbox/domain/entities/push_device.dart';

/// Body `POST /devices`.
///
/// ```json
/// { "device_id": "8f14e45f-...", "fcm_token": "dXk3...", "platform": "android" }
/// ```
class PushDeviceRequestModel {
  final PushDevice device;

  const PushDeviceRequestModel(this.device);

  Map<String, dynamic> toJson() => {
        'device_id': device.deviceId,
        'fcm_token': device.fcmToken,
        'platform': device.platform,
      };
}
