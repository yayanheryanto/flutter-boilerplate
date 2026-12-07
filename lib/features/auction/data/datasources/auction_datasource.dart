import 'package:injectable/injectable.dart';
import 'package:emas/features/auction/domain/entities/auction_item.dart';
import 'package:emas/features/auction/data/datasources/auction_dummy_data.dart';

/// Data lelang per kategori (dummy) untuk halaman kategori.
// TODO(api): ganti dengan endpoint seperti daftar lelang (`AuctionRemoteDataSource`).
abstract class AuctionDataSource {
  Future<List<AuctionItem>> getAuctionsByCategory(AuctionCategory category);
}

@Injectable(as: AuctionDataSource)
class AuctionDummyDataSource implements AuctionDataSource {
  @override
  Future<List<AuctionItem>> getAuctionsByCategory(AuctionCategory category) async {
    return itemsByCategory(category);
  }
}
