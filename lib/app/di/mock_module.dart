import 'package:injectable/injectable.dart';

import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/core/services/socket/mock_socket.dart';
import 'package:emas/features/article/data/mock/article_mock_api.dart';
import 'package:emas/features/auction/data/mock/auction_mock_api.dart';
import 'package:emas/features/auth/data/mock/auth_mock_api.dart';
import 'package:emas/features/inbox/data/mock/inbox_mock_api.dart';
import 'package:emas/features/kyc/data/mock/kyc_mock_api.dart';
import 'package:emas/features/live_auction/data/mock/live_auction_mock_socket.dart';
import 'package:emas/features/profile/data/mock/profile_mock_api.dart';
import 'package:emas/features/npl/data/mock/npl_mock_api.dart';
import 'package:emas/features/payment/data/mock/payment_mock_api.dart';
import 'package:emas/features/promo/data/mock/promo_mock_api.dart';

/// Mendaftarkan seluruh backend palsu per fitur ke `MockInterceptor`.
///
/// Fitur baru: buat `features/<fitur>/data/mock/<fitur>_mock_api.dart`
/// lalu tambahkan `...XxxMockApi().routes` di bawah.
/// Saat endpoint sungguhan siap, hapus route-nya dari sini (atau matikan
/// semua mock dengan `--dart-define=USE_MOCK=false`).
@module
abstract class MockModule {
  @singleton
  MockRegistry get mockRegistry => MockRegistry([
        ...AuthMockApi().routes,
        // Pesanan NPL membuat tagihan VA di mock pembayaran.
        ...NplMockApi(createPayment: PaymentMockApi.create, paymentStateOf: PaymentMockApi.stateOf).routes,
        ...PaymentMockApi().routes,
        ...PromoMockApi().routes,
        ...ArticleMockApi().routes,
        ...AuctionMockApi(isPurchasedNpl: NplMockApi.isIssued).routes,
        ...InboxMockApi().routes,
        ...KycMockApi().routes,
        ...ProfileMockApi().routes,
      ]);

  /// Room socket palsu per fitur (dipakai `MockSocketService`). Koneksi
  /// diputus sekali 40 detik setelah masuk untuk mencoba reconnect.
  @singleton
  MockSocketRegistry get mockSocketRegistry => MockSocketRegistry(
        // Room live auction memakai data & jadwal dari mock lelang.
        [...LiveAuctionMockSocket(infoOf: AuctionMockApi.liveRoomInfo).routes],
        simulateDropAfter: const Duration(seconds: 40),
      );
}
