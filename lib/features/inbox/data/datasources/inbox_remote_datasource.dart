import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:emas/features/inbox/data/datasources/inbox_endpoints.dart';
import 'package:emas/features/inbox/data/models/inbox_notification_model.dart';
import 'package:emas/features/inbox/data/models/push_device_request_model.dart';

part 'inbox_remote_datasource.g.dart';

/// Kontrak HTTP notifikasi. Selama `AppConfig.useMock` aktif, dijawab oleh
/// `inbox_mock_api.dart` lewat `MockInterceptor`.
@RestApi()
abstract class InboxRemoteDataSource {
  factory InboxRemoteDataSource(Dio dio, {String baseUrl}) = _InboxRemoteDataSource;

  /// Notifikasi terbaru per halaman ([page] mulai 1).
  @GET(InboxEndpoints.list)
  Future<InboxListModel> getNotifications(@Query('page') int page, @Query('per_page') int perPage);

  @GET(InboxEndpoints.detail)
  Future<InboxNotificationModel> getNotificationDetail(@Path('id') String id);

  @POST(InboxEndpoints.markRead)
  Future<void> markRead(@Path('id') String id);

  @POST(InboxEndpoints.markAllRead)
  Future<void> markAllRead();

  @POST(InboxEndpoints.devices)
  Future<void> registerDevice(@Body() PushDeviceRequestModel body);
}
