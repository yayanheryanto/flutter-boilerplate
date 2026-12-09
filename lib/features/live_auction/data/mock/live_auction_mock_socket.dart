import 'dart:async';
import 'dart:math';

import 'package:emas/core/services/socket/mock_socket.dart';
import 'package:emas/core/utils/currency_formatter.dart';

/// Info unit & jadwal untuk satu room (dari data lelang REST).
typedef LiveAuctionMockInfo = ({
  String name,
  String year,
  int basePrice,
  String location,
  DateTime startAt,
  DateTime endAt,
});

/// Server palsu room `live-auction:{auction_id}` (protokol: docs/api/live_auction.md).
///
/// - State lelang (tawaran, harga, `seq`) hidup per lelang selama app berjalan,
///   **terlepas dari koneksi**: user keluar room, bidder lain tetap menawar
///   sampai `ends_at` (seperti server sungguhan)
/// - Nama, harga dasar & jadwal dari data lelang lewat [infoOf]
///   (disambungkan ke mock lelang di `mock_module`)
/// - Snapshot saat connect / reconnect / `resync`
/// - Bidder lain menawar tiap 4–8 detik; 70% menyalip setelah user menawar
/// - Validasi penawaran: `bid_too_low`, `auction_ended`, `rate_limited`
/// - Lelang berakhir pada `ends_at` → `auction_ended`
/// - Belum mulai → `error auction_not_started`; tidak ada → `error channel_not_found`
/// - [participationOf] dipakai mock REST untuk `my_participation`
class LiveAuctionMockSocket {
  final LiveAuctionMockInfo? Function(String auctionId) infoOf;

  LiveAuctionMockSocket({required this.infoOf});

  /// State per `auction_id`, dibuat saat pertama kali ada yang masuk room.
  static final _rooms = <String, _AuctionRoomState>{};

  /// `bidder_id` user di room (dari user id token).
  static String bidderIdOf(String userId) => 'bdr_$userId';

  /// `my_participation` untuk REST: dihitung dari tawaran user saat ini.
  static Map<String, dynamic> participationOf(String auctionId, String userId) {
    final room = _rooms[auctionId];
    final bidderId = bidderIdOf(userId);
    final mine = room?.bids.where((b) => b['bidder_id'] == bidderId).toList() ?? const [];
    return {
      'has_bid': mine.isNotEmpty,
      'my_highest_bid': mine.isEmpty ? null : mine.map((b) => b['amount'] as int).reduce(max),
      'is_top_bidder': mine.isNotEmpty && room!.bids.last['bidder_id'] == bidderId,
    };
  }

  List<MockSocketRoute> get routes => [
        MockSocketRoute('live-auction:', (auctionId, client, emit) {
          final info = infoOf(auctionId);
          if (info == null) {
            return _ErrorConnection(emit, 'channel_not_found', 'Lelang tidak ditemukan.');
          }
          if (DateTime.now().isBefore(info.startAt)) {
            return _ErrorConnection(emit, 'auction_not_started', 'Lelang belum dimulai.');
          }
          final room = _rooms.putIfAbsent(auctionId, () => _AuctionRoomState(auctionId, info));
          return _RoomConnection(room, client, emit);
        }),
      ];
}

/// Koneksi yang hanya mengirim `error` saat masuk.
class _ErrorConnection implements MockSocketRoom {
  _ErrorConnection(this._send, this.code, this.message);

  final MockSocketEmit _send;
  final String code;
  final String message;

  void _emit() => _send({'type': 'error', 'code': code, 'message': message});

  @override
  void start() => _emit();

  @override
  void onReconnected() => _emit();

  @override
  void handleClientMessage(Map<String, dynamic> payload) {}

  @override
  void stop() {}
}

/// Satu client yang terhubung ke room.
class _RoomConnection implements MockSocketRoom {
  _RoomConnection(this._room, this.client, this.send) : bidderId = LiveAuctionMockSocket.bidderIdOf(client.userId);

  final _AuctionRoomState _room;
  final MockSocketClient client;
  final MockSocketEmit send;
  final String bidderId;
  DateTime? lastBidAt;

  @override
  void start() => _room.attach(this);

  @override
  void onReconnected() => _room.sendSnapshot(this);

  @override
  void handleClientMessage(Map<String, dynamic> payload) {
    switch (payload['type']) {
      case 'resync':
        _room.sendSnapshot(this);
      case 'place_bid':
        _room.handleBid(this, payload);
    }
  }

  @override
  void stop() => _room.detach(this);
}

/// State "server" satu lelang.
class _AuctionRoomState {
  _AuctionRoomState(this.auctionId, this._unit) {
    _start();
  }

  final String auctionId;
  final LiveAuctionMockInfo _unit;

  static const _rivals = [
    (id: 'bdr_as', name: 'AS.'),
    (id: 'bdr_bp', name: 'BP.'),
    (id: 'bdr_cw', name: 'CW.'),
    (id: 'bdr_dk', name: 'DK.'),
    (id: 'bdr_er', name: 'ER.'),
  ];

  final _rng = Random();
  final _connections = <_RoomConnection>{};
  final _timers = <Timer>{};

  /// Urut terlama → terbaru.
  final bids = <Map<String, dynamic>>[];

  late int _currentPrice = _unit.basePrice;

  /// Kelipatan tawaran: Rp500.000 (harga ≥ Rp50 juta), Rp100.000 (di bawahnya).
  late final int _minIncrement = _unit.basePrice >= 50000000 ? 500000 : 100000;
  late final DateTime _endsAt = _unit.endAt;
  int _viewerCount = 30;
  int _seq = 0;
  int _bidCounter = 0;
  String _status = 'live';

  /// Nomor lot = angka di akhir `auction_id` (`AUC-MM4-007` → `7`).
  String get _lotNumber {
    final digits = RegExp(r'(\d+)$').firstMatch(auctionId)?.group(1);
    return digits == null ? auctionId : '${int.parse(digits)}';
  }

  int get _minNextBid => bids.isEmpty ? _currentPrice : _currentPrice + _minIncrement;

  void _start() {
    if (!DateTime.now().isBefore(_endsAt)) {
      _status = 'ended'; // sudah lewat ends_at
      return;
    }
    bids.add(_makeBid(amount: _currentPrice, bidderId: _rivals.first.id, name: _rivals.first.name));
    _scheduleRivalBid();
    _timers.add(Timer.periodic(const Duration(seconds: 6), (_) {
      _viewerCount = (_viewerCount + _rng.nextInt(5) - 2).clamp(12, 120);
      _broadcast({'type': 'viewer_count', 'count': _viewerCount});
    }));
    _after(_endsAt.difference(DateTime.now()), _end);
  }

  void attach(_RoomConnection connection) {
    _connections.add(connection);
    sendSnapshot(connection);
  }

  void detach(_RoomConnection connection) => _connections.remove(connection);

  void handleBid(_RoomConnection from, Map<String, dynamic> payload) {
    final requestId = payload['request_id']?.toString() ?? '';
    final amount = (payload['amount'] as num?)?.toInt() ?? 0;

    void reject(String reason, String message) => _unicast(from, {
          'type': 'bid_rejected',
          'request_id': requestId,
          'reason': reason,
          'message': message,
          'min_next_bid': _minNextBid,
        });

    if (_status == 'ended') return reject('auction_ended', 'Lelang sudah berakhir.');
    final now = DateTime.now();
    final last = from.lastBidAt;
    if (last != null && now.difference(last) < const Duration(seconds: 1)) {
      return reject('rate_limited', 'Terlalu cepat, coba lagi sebentar.');
    }
    if (amount < _minNextBid) {
      return reject('bid_too_low', 'Penawaran minimal ${CurrencyFormatter.rupiah(_minNextBid)}.');
    }

    from.lastBidAt = now;
    _currentPrice = amount;
    final bid = _makeBid(amount: amount, bidderId: from.bidderId, name: 'ANDA');
    bids.add(bid);
    _unicast(from, {'type': 'bid_accepted', 'request_id': requestId, 'bid_id': bid['bid_id']});
    _broadcastBid(bid);

    if (_rng.nextDouble() < 0.7) _after(Duration(seconds: 2 + _rng.nextInt(4)), _pushRivalBid);
  }

  void _scheduleRivalBid() {
    _after(Duration(seconds: 4 + _rng.nextInt(5)), () {
      _pushRivalBid();
      _scheduleRivalBid();
    });
  }

  void _pushRivalBid() {
    if (_status == 'ended') return;
    final rival = _rivals[_rng.nextInt(_rivals.length)];
    _currentPrice += _minIncrement * (1 + _rng.nextInt(4));
    final bid = _makeBid(amount: _currentPrice, bidderId: rival.id, name: rival.name, floor: _rng.nextBool());
    bids.add(bid);
    _broadcastBid(bid);
  }

  void _broadcastBid(Map<String, dynamic> bid) =>
      _broadcast({'type': 'new_bid', 'bid': bid, 'current_price': _currentPrice, 'min_next_bid': _minNextBid});

  void _end() {
    _status = 'ended';
    _broadcast({'type': 'auction_ended', 'winning_bid': bids.isEmpty ? null : bids.last});
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
  }

  /// State penuh untuk satu client; `seq` = event broadcast terakhir.
  void sendSnapshot(_RoomConnection to) {
    to.send({
      'type': 'snapshot',
      'seq': _seq,
      'server_time': DateTime.now().toIso8601String(),
      'auction': {
        'auction_id': auctionId,
        'lot_number': _lotNumber,
        'name': _unit.name,
        'year': _unit.year,
        'location': _unit.location,
      },
      'status': _status,
      'base_price': _unit.basePrice,
      'current_price': _currentPrice,
      'min_increment': _minIncrement,
      'min_next_bid': _minNextBid,
      'viewer_count': _viewerCount,
      'ends_at': _endsAt.toIso8601String(),
      'my_bidder_id': to.bidderId,
      'bids': bids.reversed.take(50).toList(),
      'winning_bid': _status == 'ended' && bids.isNotEmpty ? bids.last : null,
    });
  }

  Map<String, dynamic> _makeBid({required int amount, required String bidderId, required String name, bool floor = false}) => {
        'bid_id': 'bid-$auctionId-${++_bidCounter}',
        'amount': amount,
        'bidder_id': bidderId,
        'bidder_name': name,
        'bidder_type': floor ? 'floor' : 'online',
        'created_at': DateTime.now().toIso8601String(),
      };

  /// Event room ke semua client: `seq` tetap naik walau tidak ada yang terhubung.
  void _broadcast(Map<String, dynamic> message) {
    final stamped = {...message, 'seq': ++_seq, 'server_time': DateTime.now().toIso8601String()};
    for (final connection in [..._connections]) {
      connection.send(stamped);
    }
  }

  /// Balasan khusus satu client (tanpa `seq`).
  void _unicast(_RoomConnection to, Map<String, dynamic> message) =>
      to.send({...message, 'server_time': DateTime.now().toIso8601String()});

  void _after(Duration delay, void Function() callback) {
    late final Timer timer;
    timer = Timer(delay, () {
      _timers.remove(timer);
      callback();
    });
    _timers.add(timer);
  }
}
