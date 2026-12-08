/// Kerangka backend socket palsu, dipakai `MockSocketService` saat
/// `AppConfig.useMock` (mirip `MockRegistry` untuk REST).
///
/// Fitur mendaftarkan room-nya di `lib/app/di/mock_module.dart` agar `core/`
/// tidak mengenal fitur.
library;

/// Identitas client yang terhubung (dari token login).
class MockSocketClient {
  final String userId;

  const MockSocketClient({required this.userId});
}

/// Mengirim pesan dari "server" ke client.
typedef MockSocketEmit = void Function(Map<String, dynamic> message);

/// Perilaku server untuk satu channel. Room tetap hidup selama koneksi putus
/// sementara (seperti server sungguhan); pesan selama terputus hilang.
abstract class MockSocketRoom {
  /// Client pertama kali terhubung.
  void start();

  /// Client tersambung ulang setelah koneksi putus (kirim snapshot lagi).
  void onReconnected();

  /// Pesan dari client.
  void handleClientMessage(Map<String, dynamic> payload);

  /// Client keluar; hentikan semua timer.
  void stop();
}

/// Membuat room untuk channel yang diawali [channelPrefix].
class MockSocketRoute {
  final String channelPrefix;
  final MockSocketRoom Function(String id, MockSocketClient client, MockSocketEmit emit) create;

  const MockSocketRoute(this.channelPrefix, this.create);
}

class MockSocketRegistry {
  final List<MockSocketRoute> routes;

  /// Simulasi koneksi putus sekali setelah durasi ini sejak connect, untuk
  /// mencoba reconnect + snapshot ulang. `null` = tidak pernah putus.
  final Duration? simulateDropAfter;

  const MockSocketRegistry(this.routes, {this.simulateDropAfter});

  MockSocketRoom? create(String channel, MockSocketClient client, MockSocketEmit emit) {
    for (final route in routes) {
      if (channel.startsWith(route.channelPrefix)) {
        return route.create(channel.substring(route.channelPrefix.length), client, emit);
      }
    }
    return null;
  }
}
