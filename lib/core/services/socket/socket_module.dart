import 'package:injectable/injectable.dart';

import 'package:emas/core/config/app_config.dart';
import 'package:emas/core/services/socket/app_socket_service.dart';
import 'package:emas/core/services/socket/mock_socket.dart';
import 'package:emas/core/services/socket/mock_socket_service.dart';
import 'package:emas/core/services/socket/web_socket_service.dart';
import 'package:emas/core/services/token_service.dart';

/// Memilih implementasi socket: mock bila `AppConfig.useMock`
/// (ikut `--dart-define=USE_MOCK`), selain itu WebSocket sungguhan.
@module
abstract class SocketModule {
  @lazySingleton
  AppSocketService socketService(MockSocketRegistry mockRegistry, TokenService tokenService) =>
      AppConfig.useMock ? MockSocketService(mockRegistry, tokenService) : WebSocketService(tokenService);
}
