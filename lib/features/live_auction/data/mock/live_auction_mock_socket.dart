import 'dart:async';
import 'dart:math';

import 'package:emas/core/services/socket/mock_socket.dart';
import 'package:emas/core/utils/currency_formatter.dart';

/// Server palsu room `live-auction:{auction_id}` (protokol: docs/api/live_auction.md).
///
/// - Snapshot saat connect / reconnect / `resync`
/// - Bidder lain menawar tiap 4–8 detik; 70% menyalip setelah user menawar
/// - Validasi penawaran: `bid_too_low` (di bawah `min_next_bid`),
///   `auction_ended`, `rate_limited` (< 1 detik dari tawaran sebelumnya)
/// - Lelang berlangsung 105 detik: `ending_soon` 15 detik sebelum `ends_at`
/// - Event broadcast membawa `seq` & `server_time`; ack/reject tidak
class LiveAuctionMockSocket {
  List<MockSocketRoute> get routes => [
        MockSocketRoute('live-auction:', (auctionId, client, emit) => _LiveAuctionRoom(auctionId, client, emit)),
      ];
}

/// Info unit untuk lelang yang sedang berlangsung di mock lelang.
const _units = {
  'AUC-MM4-001': (name: 'DAIHATSU GRAND MAX BV - 1.3', year: '2021', price: 106000000, location: 'Mega Finance Fatmawati'),
  'AUC-MM4-002': (name: 'TOYOTA AVANZA 1.5 G MT', year: '2020', price: 145000000, location: 'Mega Finance Fatmawati'),
  'AUC-MM2-001': (name: 'HONDA BEAT CBS 2022', year: '2022', price: 12500000, location: 'Mega Finance Fatmawati'),
};

class _LiveAuctionRoom implements MockSocketRoom {
  _LiveAuctionRoom(this.auctionId, this.client, this._send)
      : _unit = _units[auctionId] ??
            (name: 'UNIT LELANG $auctionId', year: '-', price: 100000000, location: 'Mega Finance'),
        _bidderId = 'bdr_${client.userId}';

  final String auctionId;
  final MockSocketClient client;
  final MockSocketEmit _send;
  final ({String name, String year, int price, String location}) _unit;
  final String _bidderId;

  static const _duration = Duration(seconds: 105);
  static const _endingSoonBefore = Duration(seconds: 15);
  static const _rivals = [
    (id: 'bdr_as', name: 'AS.'),
    (id: 'bdr_bp', name: 'BP.'),
    (id: 'bdr_cw', name: 'CW.'),
    (id: 'bdr_dk', name: 'DK.'),
    (id: 'bdr_er', name: 'ER.'),
  ];

  final _rng = Random();
  final _bids = <Map<String, dynamic>>[];
  final _timers = <Timer>{};

  late int _currentPrice = _unit.price;
  /// Kelipatan tawaran: Rp500.000 (harga ≥ Rp50 juta), Rp100.000 (di bawahnya).
  late final int _minIncrement = _unit.price >= 50000000 ? 500000 : 100000;
  late DateTime _endsAt;
  int _viewerCount = 30;
  int _seq = 0;
  int _bidCounter = 0;
  DateTime? _lastOwnBidAt;
  String _status = 'live';
  bool _stopped = false;

  /// Nomor lot = angka di akhir `auction_id` (`AUC-MM4-007` → `7`).
  String get _lotNumber {
    final digits = RegExp(r'(\d+)$').firstMatch(auctionId)?.group(1);
    return digits == null ? auctionId : '${int.parse(digits)}';
  }

  int get _minNextBid => _bids.isEmpty ? _currentPrice : _currentPrice + _minIncrement;

  @override
  void start() {
    _endsAt = DateTime.now().add(_duration);
    _bids.add(_makeBid(amount: _currentPrice, bidderId: _rivals.first.id, name: _rivals.first.name));
    _sendSnapshot();
    _scheduleRivalBid();
    _every(const Duration(seconds: 6), () {
      _viewerCount = (_viewerCount + _rng.nextInt(5) - 2).clamp(12, 120);
      _broadcast({'type': 'viewer_count', 'count': _viewerCount});
    });
    _after(_duration - _endingSoonBefore, () {
      _status = 'ending_soon';
      _broadcast({'type': 'ending_soon', 'ends_at': _endsAt.toIso8601String()});
    });
    _after(_duration, _end);
  }

  @override
  void onReconnected() => _sendSnapshot();

  @override
  void handleClientMessage(Map<String, dynamic> payload) {
    if (_stopped) return;
    switch (payload['type']) {
      case 'resync':
        _sendSnapshot();
      case 'place_bid':
        _handleBid(payload);
    }
  }

  void _handleBid(Map<String, dynamic> payload) {
    final requestId = payload['request_id']?.toString() ?? '';
    final amount = (payload['amount'] as num?)?.toInt() ?? 0;

    void reject(String reason, String message) => _unicast({
          'type': 'bid_rejected',
          'request_id': requestId,
          'reason': reason,
          'message': message,
          'min_next_bid': _minNextBid,
        });

    if (_status == 'ended') return reject('auction_ended', 'Lelang sudah berakhir.');
    final now = DateTime.now();
    if (_lastOwnBidAt != null && now.difference(_lastOwnBidAt!) < const Duration(seconds: 1)) {
      return reject('rate_limited', 'Terlalu cepat, coba lagi sebentar.');
    }
    if (amount < _minNextBid) {
      return reject('bid_too_low', 'Penawaran minimal ${CurrencyFormatter.rupiah(_minNextBid)}.');
    }

    _lastOwnBidAt = now;
    _currentPrice = amount;
    final bid = _makeBid(amount: amount, bidderId: _bidderId, name: 'ANDA');
    _bids.add(bid);
    _unicast({'type': 'bid_accepted', 'request_id': requestId, 'bid_id': bid['bid_id']});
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
    _bids.add(bid);
    _broadcastBid(bid);
  }

  void _broadcastBid(Map<String, dynamic> bid) =>
      _broadcast({'type': 'new_bid', 'bid': bid, 'current_price': _currentPrice, 'min_next_bid': _minNextBid});

  void _end() {
    _status = 'ended';
    _broadcast({'type': 'auction_ended', 'winning_bid': _bids.isEmpty ? null : _bids.last});
    _cancelTimers();
  }

  void _sendSnapshot() {
    _broadcast({
      'type': 'snapshot',
      'auction': {
        'auction_id': auctionId,
        'lot_number': _lotNumber,
        'name': _unit.name,
        'year': _unit.year,
        'location': _unit.location,
      },
      'status': _status,
      'base_price': _unit.price,
      'current_price': _currentPrice,
      'min_increment': _minIncrement,
      'min_next_bid': _minNextBid,
      'viewer_count': _viewerCount,
      'ends_at': _endsAt.toIso8601String(),
      'my_bidder_id': _bidderId,
      'bids': _bids.reversed.take(50).toList(),
      'winning_bid': _status == 'ended' && _bids.isNotEmpty ? _bids.last : null,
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

  /// Event room: `seq` naik walau client sedang terputus (pesan hilang → celah).
  void _broadcast(Map<String, dynamic> message) {
    if (_stopped) return;
    _send({...message, 'seq': ++_seq, 'server_time': DateTime.now().toIso8601String()});
  }

  /// Balasan khusus client ini (tanpa `seq`).
  void _unicast(Map<String, dynamic> message) {
    if (_stopped) return;
    _send({...message, 'server_time': DateTime.now().toIso8601String()});
  }

  void _after(Duration delay, void Function() callback) {
    if (_stopped) return;
    late final Timer timer;
    timer = Timer(delay, () {
      _timers.remove(timer);
      if (!_stopped) callback();
    });
    _timers.add(timer);
  }

  void _every(Duration interval, void Function() callback) {
    if (_stopped) return;
    _timers.add(Timer.periodic(interval, (_) {
      if (!_stopped && _status != 'ended') callback();
    }));
  }

  void _cancelTimers() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
  }

  @override
  void stop() {
    _stopped = true;
    _cancelTimers();
  }
}
