import 'package:injectable/injectable.dart';

import 'package:emas/core/network/dio_client.dart';
import 'package:emas/features/inbox/data/datasources/inbox_remote_datasource.dart';

/// DI module fitur notifikasi (inbox) — mendaftarkan datasource Retrofit.
@module
abstract class InboxModule {
  @lazySingleton
  InboxRemoteDataSource inboxRemoteDataSource(DioClient client) => InboxRemoteDataSource(client.dio);
}
