import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/core/network/models/pagination_model.dart';
import 'package:emas/features/auction/data/datasources/auction_endpoints.dart';

/// Mock lelang (satu lelang = satu unit).
///
/// `GET /auctions?product_id=&status=&page=&per_page=` — dipakai daftar dari
/// daftar lelang (`per_page=10` + infinite scroll), Ikut Lelang (`per_page=50`)
/// dan Jadwal Lelang (`product_id=all&per_page=5`):
/// - response `{items, pagination}`; `per_page` default 10, maks. 50
/// - `q` (nama/lokasi), `sort=newest|lowest_price|highest_price`,
///   `min_price`, `max_price`; tanpa `sort` → `start_at` terdekat
/// - total 25 lelang aktif (13 mobil, 12 motor); AUC-MM2-006 sudah selesai
/// - urut `start_at` terdekat; `product_id=all` / kosong = semua kategori
/// - hanya lelang akan datang / sedang berlangsung (yang selesai tidak dikirim)
/// - `status=live|upcoming` opsional; `product_id=all` / kosong → semua;
///   `product_id` lain → `[]` ("Belum ada lelang saat ini")
/// - jadwal sebagian lelang relatif terhadap sekarang agar status masuk akal
///
/// `GET /auctions/{auction_id}` → detail lengkap + `start_at`/`end_at`/`status`
/// (jadwal sama dengan daftar); id tidak dikenal → 404.
class AuctionMockApi {
  /// NPL hasil pembelian di mock Beli NPL (disambungkan di `mock_module`)
  /// juga dianggap valid saat verifikasi.
  final bool Function(String nplNumber)? isPurchasedNpl;

  AuctionMockApi({this.isPurchasedNpl});

  /// Gambar contoh dari picsum.photos (seed per foto).
  static String _image(String seed) => 'https://picsum.photos/seed/$seed/600/420';

  static const productCar = 'MM4';
  static const productMotorcycle = 'MM2';

  static const _delay = Duration(milliseconds: 600);

  static const _adminFee = 2500000;

  static const _notes = [
    'Terdapat pengenaan biaya admin sebesar 1% dari harga yang disepakati.',
    'Terdapat biaya kirim jika barang ingin dikirim.',
  ];

  static final List<Map<String, dynamic>> _auctions = [..._baseAuctions, ..._extraAuctions()];

  /// 14 lelang tambahan (7 mobil `AUC-MM4-007…013`, 7 motor `AUC-MM2-007…013`)
  /// berjadwal 19–31 Des 2026, agar daftar "semua" berisi 25 lelang aktif
  /// (3 halaman `per_page=10`).
  static List<Map<String, dynamic>> _extraAuctions() {
    const cars = [
      ('HONDA BRIO SATYA E CVT', 'Honda', 'Brio', 'Satya E CVT', '2019', 112000000, 'Fatmawati', 'JKS', 'Jakarta Selatan'),
      ('SUZUKI ERTIGA GL MT', 'Suzuki', 'Ertiga', 'GL MT', '2018', 128000000, 'Bekasi', 'BKS', 'Bekasi'),
      ('TOYOTA CALYA G AT', 'Toyota', 'Calya', 'G AT', '2020', 119000000, 'Depok', 'DPK', 'Depok'),
      ('MITSUBISHI L300 PICK UP', 'Mitsubishi', 'L300', 'Pick Up', '2017', 98000000, 'Tangerang', 'TNG', 'Tangerang'),
      ('DAIHATSU SIGRA R MT', 'Daihatsu', 'Sigra', 'R MT', '2021', 116000000, 'Bogor', 'BGR', 'Bogor'),
      ('NISSAN GRAND LIVINA XV', 'Nissan', 'Grand Livina', 'XV', '2016', 87000000, 'Jakarta Timur', 'JKT', 'Jakarta Timur'),
      ('HONDA HR-V 1.5 E CVT', 'Honda', 'HR-V', '1.5 E CVT', '2019', 215000000, 'Fatmawati', 'JKS', 'Jakarta Selatan'),
    ];
    const motors = [
      ('HONDA BEAT CBS 2021', 'Honda', 'Beat', 'CBS', '2021', 9800000, 'Depok', 'DPK', 'Depok'),
      ('YAMAHA NMAX 155 2020', 'Yamaha', 'NMAX', '155', '2020', 21500000, 'Bekasi', 'BKS', 'Bekasi'),
      ('HONDA VARIO 125 2019', 'Honda', 'Vario', '125', '2019', 12500000, 'Tangerang', 'TNG', 'Tangerang'),
      ('SUZUKI SATRIA F150 2018', 'Suzuki', 'Satria', 'F150', '2018', 11200000, 'Bogor', 'BGR', 'Bogor'),
      ('YAMAHA MIO M3 2020', 'Yamaha', 'Mio', 'M3', '2020', 8700000, 'Jakarta Timur', 'JKT', 'Jakarta Timur'),
      ('HONDA SCOOPY 2021', 'Honda', 'Scoopy', 'Stylish', '2021', 15800000, 'Fatmawati', 'JKS', 'Jakarta Selatan'),
      ('KAWASAKI NINJA 250 2017', 'Kawasaki', 'Ninja', '250 FI', '2017', 29500000, 'Depok', 'DPK', 'Depok'),
    ];
    const grades = ['A', 'B', 'C', 'B'];
    Map<String, dynamic> build(
      (String, String, String, String, String, int, String, String, String) u,
      String productId,
      int index,
    ) {
      final number = (index + 7).toString().padLeft(3, '0');
      final id = 'AUC-$productId-$number';
      final seed = 'emas-${id.toLowerCase()}';
      final day = 19 + index * 2 - (productId == productCar ? 0 : 1);
      final hour = productId == productCar ? 10 : 13;
      final condition = 70 + (index * 3) % 20;
      final isCar = productId == productCar;
      return {
        'auction_id': id,
        'created_at': '2026-11-${(10 + index * 2 + (isCar ? 0 : 1)).toString().padLeft(2, '0')}T09:00:00+07:00',
        'product_id': productId,
        'name': u.$1,
        'year': u.$5,
        'price': u.$6,
        'condition_percent': condition,
        'location': u.$7,
        'auction_start': '2026-12-${day.toString().padLeft(2, '0')}T$hour:00:00+07:00',
        'auction_end': '2026-12-${day.toString().padLeft(2, '0')}T${hour + 2}:00:00+07:00',
        'branch': {'code': u.$8, 'name': u.$9},
        'unit_block': String.fromCharCode(65 + index),
        'pic': {'name': 'Rina', 'phone': '08131234${number}0'},
        'image_urls': [for (var i = 1; i <= 4; i++) _image('$seed-$i')],
        'grades': [
          for (final (i, name) in ['Interior', 'Eksterior', 'Rangka', 'Mesin'].indexed)
            {'name': name, 'grade': grades[(i + index) % grades.length]},
        ],
        'specs': [
          {'label': 'Merk', 'value': u.$2},
          {'label': 'Series', 'value': u.$3},
          {'label': 'Tipe', 'value': u.$4},
          {'label': 'Tahun Kendaraan', 'value': u.$5},
          {'label': 'Transmisi', 'value': isCar ? (u.$4.contains('AT') || u.$4.contains('CVT') ? 'AT' : 'MT') : 'Matic'},
          {'label': 'No Polisi', 'value': 'B ${1200 + index * 37} ${isCar ? 'KZA' : 'PQR'}'},
          {'label': 'Warna', 'value': const ['Putih', 'Hitam', 'Silver', 'Merah'][index % 4]},
          {'label': 'Kilometer', 'value': '${(isCar ? 60 : 20) + index * 5}.000'},
          {'label': 'Bahan Bakar', 'value': 'Bensin'},
          {'label': 'Kondisi', 'value': '$condition%'},
        ],
        'documents': [
          {'name': 'BPKB Fisik', 'available': true},
          {'name': 'STNK Fisik', 'available': index.isEven},
          {'name': 'Faktur', 'available': true},
          {'name': 'KTP Pemilik', 'available': index % 3 == 0},
        ],
        'description': 'Unit tarikan dalam kondisi layak jalan. Data contoh untuk mencoba pagination.',
      };
    }

    return [
      for (final (i, u) in cars.indexed) build(u, productCar, i),
      for (final (i, u) in motors.indexed) build(u, productMotorcycle, i),
    ];
  }

  static final List<Map<String, dynamic>> _baseAuctions = [
    {
      'auction_id': 'AUC-MM4-001',
      'created_at': '2026-11-28T09:15:00+07:00',
      'product_id': 'MM4',
      'name': 'DAIHATSU GRAND MAX BV - 1.3',
      'year': '2021',
      'price': 106000000,
      'condition_percent': 80,
      'location': 'Fatmawati',
      'auction_start': '2026-12-12T10:00:00+07:00',
      'auction_end': '2026-12-12T13:00:00+07:00',
      'branch': {'code': 'JKS', 'name': 'Jakarta Selatan'},
      'unit_block': 'A',
      'pic': {'name': 'Dinda', 'phone': '0817637826372'},
      'image_urls': [_image('emas-auc-mm4-001-1'), _image('emas-auc-mm4-001-2'), _image('emas-auc-mm4-001-3'), _image('emas-auc-mm4-001-4'), _image('emas-auc-mm4-001-5'), _image('emas-auc-mm4-001-6'), _image('emas-auc-mm4-001-7'), _image('emas-auc-mm4-001-8'), _image('emas-auc-mm4-001-9'), _image('emas-auc-mm4-001-10'), _image('emas-auc-mm4-001-11'), _image('emas-auc-mm4-001-12')],
      'grades': [
        {'name': 'Interior', 'grade': 'A'},
        {'name': 'Eksterior', 'grade': 'D'},
        {'name': 'Rangka', 'grade': 'B'},
        {'name': 'Mesin', 'grade': 'C'},
      ],
      'specs': [
        {'label': 'Merk', 'value': 'Daihatsu'},
        {'label': 'Series', 'value': 'Grand Max'},
        {'label': 'Tipe', 'value': 'BV 1.3'},
        {'label': 'Tahun Kendaraan', 'value': '2021'},
        {'label': 'Transmisi', 'value': 'MT'},
        {'label': 'Kapasitas Mesin', 'value': '1.3'},
        {'label': 'No Polisi', 'value': 'B 4811 BBC'},
        {'label': 'No Rangka', 'value': 'MHKV1AA2JMK012345'},
        {'label': 'No Mesin', 'value': '3SZ-B123456'},
        {'label': 'Warna', 'value': 'Silver'},
        {'label': 'Kilometer', 'value': '80.000'},
        {'label': 'Bahan Bakar', 'value': 'Bensin'},
        {'label': 'Kondisi', 'value': '80%'},
        {'label': 'Tanggal STNK', 'value': '01-12-2026'},
      ],
      'documents': [
        {'name': 'BPKB Fisik', 'available': true},
        {'name': 'STNK Fisik', 'available': true},
        {'name': 'Faktur', 'available': true},
        {'name': 'Kuitansi', 'available': true},
        {'name': 'KTP Pemilik', 'available': false},
      ],
      'description': 'Unit operasional, mesin halus. Cat bagian pintu belakang kusam.',
    },
    {
      'auction_id': 'AUC-MM4-002',
      'created_at': '2026-12-03T14:20:00+07:00',
      'product_id': 'MM4',
      'name': 'TOYOTA AVANZA 1.5 G MT',
      'year': '2020',
      'price': 145000000,
      'condition_percent': 85,
      'location': 'Fatmawati',
      'auction_start': '2026-12-13T10:00:00+07:00',
      'auction_end': '2026-12-13T13:00:00+07:00',
      'branch': {'code': 'JKS', 'name': 'Jakarta Selatan'},
      'unit_block': 'A',
      'pic': {'name': 'Dinda', 'phone': '0817637826372'},
      'image_urls': [_image('emas-auc-mm4-002-1'), _image('emas-auc-mm4-002-2'), _image('emas-auc-mm4-002-3'), _image('emas-auc-mm4-002-4'), _image('emas-auc-mm4-002-5')],
      'grades': [
        {'name': 'Interior', 'grade': 'B'},
        {'name': 'Eksterior', 'grade': 'B'},
        {'name': 'Rangka', 'grade': 'A'},
        {'name': 'Mesin', 'grade': 'B'},
      ],
      'specs': [
        {'label': 'Merk', 'value': 'Toyota'},
        {'label': 'Series', 'value': 'Avanza'},
        {'label': 'Tipe', 'value': '1.5 G MT'},
        {'label': 'Tahun Kendaraan', 'value': '2020'},
        {'label': 'Transmisi', 'value': 'MT'},
        {'label': 'Kapasitas Mesin', 'value': '1.5'},
        {'label': 'No Polisi', 'value': 'B 1290 KJT'},
        {'label': 'No Rangka', 'value': 'MHKM1BA3JLK098765'},
        {'label': 'No Mesin', 'value': '2NR-C654321'},
        {'label': 'Warna', 'value': 'Hitam'},
        {'label': 'Kilometer', 'value': '65.320'},
        {'label': 'Bahan Bakar', 'value': 'Bensin'},
        {'label': 'Kondisi', 'value': '85%'},
        {'label': 'Tanggal STNK', 'value': '14-03-2027'},
      ],
      'documents': [
        {'name': 'BPKB Fisik', 'available': true},
        {'name': 'STNK Fisik', 'available': true},
        {'name': 'Faktur', 'available': true},
        {'name': 'Kuitansi', 'available': true},
        {'name': 'KTP Pemilik', 'available': true},
      ],
      'description': 'Tangan pertama, servis rutin di bengkel resmi. Ban depan perlu diganti.',
    },
    {
      'auction_id': 'AUC-MM4-003',
      'created_at': '2026-11-30T10:05:00+07:00',
      'product_id': 'MM4',
      'name': 'HONDA BRIO SATYA E CVT',
      'year': '2021',
      'price': 110000000,
      'condition_percent': 90,
      'location': 'Jakarta Selatan',
      'auction_start': '2026-12-14T11:00:00+07:00',
      'auction_end': '2026-12-14T14:00:00+07:00',
      'branch': {'code': 'JKS', 'name': 'Jakarta Selatan'},
      'unit_block': 'B',
      'pic': {'name': 'Raka', 'phone': '081298765432'},
      'image_urls': [_image('emas-auc-mm4-003-1'), _image('emas-auc-mm4-003-2'), _image('emas-auc-mm4-003-3'), _image('emas-auc-mm4-003-4'), _image('emas-auc-mm4-003-5')],
      'grades': [
        {'name': 'Interior', 'grade': 'A'},
        {'name': 'Eksterior', 'grade': 'B'},
        {'name': 'Rangka', 'grade': 'A'},
        {'name': 'Mesin', 'grade': 'A'},
      ],
      'specs': [
        {'label': 'Merk', 'value': 'Honda'},
        {'label': 'Series', 'value': 'Brio'},
        {'label': 'Tipe', 'value': 'Satya E CVT'},
        {'label': 'Tahun Kendaraan', 'value': '2021'},
        {'label': 'Transmisi', 'value': 'CVT'},
        {'label': 'Kapasitas Mesin', 'value': '1.2'},
        {'label': 'No Polisi', 'value': 'B 2671 SFA'},
        {'label': 'No Rangka', 'value': 'MHRDD1850MJ203344'},
        {'label': 'No Mesin', 'value': 'L12B-3204567'},
        {'label': 'Warna', 'value': 'Merah'},
        {'label': 'Kilometer', 'value': '41.870'},
        {'label': 'Bahan Bakar', 'value': 'Bensin'},
        {'label': 'Kondisi', 'value': '90%'},
        {'label': 'Tanggal STNK', 'value': '20-11-2026'},
      ],
      'documents': [
        {'name': 'BPKB Fisik', 'available': true},
        {'name': 'STNK Fisik', 'available': true},
        {'name': 'Faktur', 'available': true},
        {'name': 'Kuitansi', 'available': false},
        {'name': 'KTP Pemilik', 'available': true},
      ],
      'description': 'Kondisi sangat baik, interior bersih. AC dingin.',
    },
    {
      'auction_id': 'AUC-MM4-004',
      'created_at': '2026-12-05T08:45:00+07:00',
      'product_id': 'MM4',
      'name': 'MITSUBISHI XPANDER ULTIMATE',
      'year': '2022',
      'price': 180000000,
      'condition_percent': 90,
      'location': 'Bekasi',
      'auction_start': '2026-12-15T13:00:00+07:00',
      'auction_end': '2026-12-15T16:00:00+07:00',
      'branch': {'code': 'BKS', 'name': 'Bekasi'},
      'unit_block': 'B',
      'pic': {'name': 'Raka', 'phone': '081298765432'},
      'image_urls': [_image('emas-auc-mm4-004-1'), _image('emas-auc-mm4-004-2'), _image('emas-auc-mm4-004-3'), _image('emas-auc-mm4-004-4'), _image('emas-auc-mm4-004-5')],
      'grades': [
        {'name': 'Interior', 'grade': 'A'},
        {'name': 'Eksterior', 'grade': 'A'},
        {'name': 'Rangka', 'grade': 'A'},
        {'name': 'Mesin', 'grade': 'B'},
      ],
      'specs': [
        {'label': 'Merk', 'value': 'Mitsubishi'},
        {'label': 'Series', 'value': 'Xpander'},
        {'label': 'Tipe', 'value': 'Ultimate AT'},
        {'label': 'Tahun Kendaraan', 'value': '2022'},
        {'label': 'Transmisi', 'value': 'AT'},
        {'label': 'Kapasitas Mesin', 'value': '1.5'},
        {'label': 'No Polisi', 'value': 'B 1987 PLM'},
        {'label': 'No Rangka', 'value': 'MK2NCWHANNJ004321'},
        {'label': 'No Mesin', 'value': '4A91-KU8765'},
        {'label': 'Warna', 'value': 'Putih'},
        {'label': 'Kilometer', 'value': '38.400'},
        {'label': 'Bahan Bakar', 'value': 'Bensin'},
        {'label': 'Kondisi', 'value': '90%'},
        {'label': 'Tanggal STNK', 'value': '08-06-2027'},
      ],
      'documents': [
        {'name': 'BPKB Fisik', 'available': true},
        {'name': 'STNK Fisik', 'available': true},
        {'name': 'Faktur', 'available': true},
        {'name': 'Kuitansi', 'available': true},
        {'name': 'KTP Pemilik', 'available': true},
      ],
      'description': 'Kendaraan tangan pertama, tidak ada lecet pada body. Audio tidak berfungsi.',
    },
    {
      'auction_id': 'AUC-MM4-005',
      'created_at': '2026-11-25T16:30:00+07:00',
      'product_id': 'MM4',
      'name': 'SUZUKI XL7 BETA AT',
      'year': '2021',
      'price': 155000000,
      'condition_percent': 80,
      'location': 'Depok',
      'auction_start': '2026-12-16T10:00:00+07:00',
      'auction_end': '2026-12-16T13:00:00+07:00',
      'branch': {'code': 'DPK', 'name': 'Depok'},
      'unit_block': 'C',
      'pic': {'name': 'Sari', 'phone': '081377788899'},
      'image_urls': [_image('emas-auc-mm4-005-1'), _image('emas-auc-mm4-005-2'), _image('emas-auc-mm4-005-3'), _image('emas-auc-mm4-005-4'), _image('emas-auc-mm4-005-5')],
      'grades': [
        {'name': 'Interior', 'grade': 'B'},
        {'name': 'Eksterior', 'grade': 'C'},
        {'name': 'Rangka', 'grade': 'B'},
        {'name': 'Mesin', 'grade': 'B'},
      ],
      'specs': [
        {'label': 'Merk', 'value': 'Suzuki'},
        {'label': 'Series', 'value': 'XL7'},
        {'label': 'Tipe', 'value': 'Beta AT'},
        {'label': 'Tahun Kendaraan', 'value': '2021'},
        {'label': 'Transmisi', 'value': 'AT'},
        {'label': 'Kapasitas Mesin', 'value': '1.5'},
        {'label': 'No Polisi', 'value': 'F 1543 ABD'},
        {'label': 'No Rangka', 'value': 'MHYKZE81SMJ110022'},
        {'label': 'No Mesin', 'value': 'K15B-1122334'},
        {'label': 'Warna', 'value': 'Abu-abu'},
        {'label': 'Kilometer', 'value': '52.110'},
        {'label': 'Bahan Bakar', 'value': 'Bensin'},
        {'label': 'Kondisi', 'value': '80%'},
        {'label': 'Tanggal STNK', 'value': '25-01-2027'},
      ],
      'documents': [
        {'name': 'BPKB Fisik', 'available': true},
        {'name': 'STNK Fisik', 'available': true},
        {'name': 'Faktur', 'available': false},
        {'name': 'Kuitansi', 'available': true},
        {'name': 'KTP Pemilik', 'available': true},
      ],
      'description': 'Bumper depan baret ringan. Mesin dan transmisi normal.',
    },
    {
      'auction_id': 'AUC-MM4-006',
      'created_at': '2026-12-01T11:10:00+07:00',
      'product_id': 'MM4',
      'name': 'DAIHATSU TERIOS R MT',
      'year': '2019',
      'price': 135000000,
      'condition_percent': 75,
      'location': 'Bogor',
      'auction_start': '2026-12-17T09:00:00+07:00',
      'auction_end': '2026-12-17T12:00:00+07:00',
      'branch': {'code': 'BGR', 'name': 'Bogor'},
      'unit_block': 'C',
      'pic': {'name': 'Sari', 'phone': '081377788899'},
      'image_urls': [_image('emas-auc-mm4-006-1'), _image('emas-auc-mm4-006-2'), _image('emas-auc-mm4-006-3'), _image('emas-auc-mm4-006-4'), _image('emas-auc-mm4-006-5')],
      'grades': [
        {'name': 'Interior', 'grade': 'C'},
        {'name': 'Eksterior', 'grade': 'C'},
        {'name': 'Rangka', 'grade': 'B'},
        {'name': 'Mesin', 'grade': 'C'},
      ],
      'specs': [
        {'label': 'Merk', 'value': 'Daihatsu'},
        {'label': 'Series', 'value': 'Terios'},
        {'label': 'Tipe', 'value': 'R MT'},
        {'label': 'Tahun Kendaraan', 'value': '2019'},
        {'label': 'Transmisi', 'value': 'MT'},
        {'label': 'Kapasitas Mesin', 'value': '1.5'},
        {'label': 'No Polisi', 'value': 'F 1122 KLM'},
        {'label': 'No Rangka', 'value': 'MHKG2CJ2JKK778899'},
        {'label': 'No Mesin', 'value': '2NR-F998877'},
        {'label': 'Warna', 'value': 'Hitam'},
        {'label': 'Kilometer', 'value': '97.640'},
        {'label': 'Bahan Bakar', 'value': 'Bensin'},
        {'label': 'Kondisi', 'value': '75%'},
        {'label': 'Tanggal STNK', 'value': '30-09-2026'},
      ],
      'documents': [
        {'name': 'BPKB Fisik', 'available': true},
        {'name': 'STNK Fisik', 'available': false},
        {'name': 'Faktur', 'available': true},
        {'name': 'Kuitansi', 'available': true},
        {'name': 'KTP Pemilik', 'available': false},
      ],
      'description': 'Pemakaian luar kota, kaki-kaki perlu perawatan. STNK fisik menyusul.',
    },
    {
      'auction_id': 'AUC-MM2-001',
      'created_at': '2026-12-04T09:00:00+07:00',
      'product_id': 'MM2',
      'name': 'HONDA BEAT CBS 2022',
      'year': '2022',
      'price': 12500000,
      'condition_percent': 90,
      'location': 'Fatmawati',
      'auction_start': '2026-12-12T13:00:00+07:00',
      'auction_end': '2026-12-12T15:00:00+07:00',
      'branch': {'code': 'JKS', 'name': 'Jakarta Selatan'},
      'unit_block': 'D',
      'pic': {'name': 'Bayu', 'phone': '081212341234'},
      'image_urls': [_image('emas-auc-mm2-001-1'), _image('emas-auc-mm2-001-2'), _image('emas-auc-mm2-001-3'), _image('emas-auc-mm2-001-4'), _image('emas-auc-mm2-001-5')],
      'grades': [
        {'name': 'Interior', 'grade': 'A'},
        {'name': 'Eksterior', 'grade': 'B'},
        {'name': 'Rangka', 'grade': 'A'},
        {'name': 'Mesin', 'grade': 'A'},
      ],
      'specs': [
        {'label': 'Merk', 'value': 'Honda'},
        {'label': 'Series', 'value': 'Beat'},
        {'label': 'Tipe', 'value': 'CBS'},
        {'label': 'Tahun Kendaraan', 'value': '2022'},
        {'label': 'Transmisi', 'value': 'Matic'},
        {'label': 'Kapasitas Mesin', 'value': '110 cc'},
        {'label': 'No Polisi', 'value': 'B 3456 UJK'},
        {'label': 'No Rangka', 'value': 'MH1JM9116NK123456'},
        {'label': 'No Mesin', 'value': 'JM91E-1234567'},
        {'label': 'Warna', 'value': 'Putih'},
        {'label': 'Kilometer', 'value': '12.400'},
        {'label': 'Bahan Bakar', 'value': 'Bensin'},
        {'label': 'Kondisi', 'value': '90%'},
        {'label': 'Tanggal STNK', 'value': '11-02-2027'},
      ],
      'documents': [
        {'name': 'BPKB Fisik', 'available': true},
        {'name': 'STNK Fisik', 'available': true},
        {'name': 'Faktur', 'available': true},
        {'name': 'Kuitansi', 'available': true},
        {'name': 'KTP Pemilik', 'available': true},
      ],
      'description': 'Tangan pertama, pemakaian dalam kota. Body mulus.',
    },
    {
      'auction_id': 'AUC-MM2-002',
      'created_at': '2026-11-27T13:40:00+07:00',
      'product_id': 'MM2',
      'name': 'YAMAHA NMAX 155 ABS 2021',
      'year': '2021',
      'price': 22000000,
      'condition_percent': 85,
      'location': 'Tangerang',
      'auction_start': '2026-12-13T10:00:00+07:00',
      'auction_end': '2026-12-13T12:00:00+07:00',
      'branch': {'code': 'TNG', 'name': 'Tangerang'},
      'unit_block': 'D',
      'pic': {'name': 'Bayu', 'phone': '081212341234'},
      'image_urls': [_image('emas-auc-mm2-002-1'), _image('emas-auc-mm2-002-2'), _image('emas-auc-mm2-002-3'), _image('emas-auc-mm2-002-4'), _image('emas-auc-mm2-002-5')],
      'grades': [
        {'name': 'Interior', 'grade': 'B'},
        {'name': 'Eksterior', 'grade': 'B'},
        {'name': 'Rangka', 'grade': 'A'},
        {'name': 'Mesin', 'grade': 'B'},
      ],
      'specs': [
        {'label': 'Merk', 'value': 'Yamaha'},
        {'label': 'Series', 'value': 'NMAX'},
        {'label': 'Tipe', 'value': '155 ABS'},
        {'label': 'Tahun Kendaraan', 'value': '2021'},
        {'label': 'Transmisi', 'value': 'Matic'},
        {'label': 'Kapasitas Mesin', 'value': '155 cc'},
        {'label': 'No Polisi', 'value': 'B 4521 TRE'},
        {'label': 'No Rangka', 'value': 'MH3SG3190MK654321'},
        {'label': 'No Mesin', 'value': 'G3E4E-0654321'},
        {'label': 'Warna', 'value': 'Hitam'},
        {'label': 'Kilometer', 'value': '21.900'},
        {'label': 'Bahan Bakar', 'value': 'Bensin'},
        {'label': 'Kondisi', 'value': '85%'},
        {'label': 'Tanggal STNK', 'value': '05-10-2026'},
      ],
      'documents': [
        {'name': 'BPKB Fisik', 'available': true},
        {'name': 'STNK Fisik', 'available': true},
        {'name': 'Faktur', 'available': true},
        {'name': 'Kuitansi', 'available': false},
        {'name': 'KTP Pemilik', 'available': true},
      ],
      'description': 'Lampu sein kiri retak. Mesin halus.',
    },
    {
      'auction_id': 'AUC-MM2-003',
      'created_at': '2026-12-06T10:25:00+07:00',
      'product_id': 'MM2',
      'name': 'HONDA VARIO 125 CBS 2022',
      'year': '2022',
      'price': 16500000,
      'condition_percent': 95,
      'location': 'Jakarta Timur',
      'auction_start': '2026-12-14T09:00:00+07:00',
      'auction_end': '2026-12-14T11:00:00+07:00',
      'branch': {'code': 'JKT', 'name': 'Jakarta Timur'},
      'unit_block': 'E',
      'pic': {'name': 'Nita', 'phone': '085711223344'},
      'image_urls': [_image('emas-auc-mm2-003-1'), _image('emas-auc-mm2-003-2'), _image('emas-auc-mm2-003-3'), _image('emas-auc-mm2-003-4'), _image('emas-auc-mm2-003-5')],
      'grades': [
        {'name': 'Interior', 'grade': 'A'},
        {'name': 'Eksterior', 'grade': 'A'},
        {'name': 'Rangka', 'grade': 'A'},
        {'name': 'Mesin', 'grade': 'A'},
      ],
      'specs': [
        {'label': 'Merk', 'value': 'Honda'},
        {'label': 'Series', 'value': 'Vario'},
        {'label': 'Tipe', 'value': '125 CBS'},
        {'label': 'Tahun Kendaraan', 'value': '2022'},
        {'label': 'Transmisi', 'value': 'Matic'},
        {'label': 'Kapasitas Mesin', 'value': '125 cc'},
        {'label': 'No Polisi', 'value': 'B 6677 SDA'},
        {'label': 'No Rangka', 'value': 'MH1JFZ116NK998877'},
        {'label': 'No Mesin', 'value': 'JFZ1E-2998877'},
        {'label': 'Warna', 'value': 'Merah'},
        {'label': 'Kilometer', 'value': '9.870'},
        {'label': 'Bahan Bakar', 'value': 'Bensin'},
        {'label': 'Kondisi', 'value': '95%'},
        {'label': 'Tanggal STNK', 'value': '19-04-2027'},
      ],
      'documents': [
        {'name': 'BPKB Fisik', 'available': true},
        {'name': 'STNK Fisik', 'available': true},
        {'name': 'Faktur', 'available': true},
        {'name': 'Kuitansi', 'available': true},
        {'name': 'KTP Pemilik', 'available': true},
      ],
      'description': 'Seperti baru, jarak tempuh rendah.',
    },
    {
      'auction_id': 'AUC-MM2-004',
      'created_at': '2026-11-29T15:55:00+07:00',
      'product_id': 'MM2',
      'name': 'YAMAHA AEROX 155 VVA 2021',
      'year': '2021',
      'price': 19500000,
      'condition_percent': 80,
      'location': 'Bekasi',
      'auction_start': '2026-12-15T10:00:00+07:00',
      'auction_end': '2026-12-15T12:00:00+07:00',
      'branch': {'code': 'BKS', 'name': 'Bekasi'},
      'unit_block': 'E',
      'pic': {'name': 'Nita', 'phone': '085711223344'},
      'image_urls': [_image('emas-auc-mm2-004-1'), _image('emas-auc-mm2-004-2'), _image('emas-auc-mm2-004-3'), _image('emas-auc-mm2-004-4'), _image('emas-auc-mm2-004-5')],
      'grades': [
        {'name': 'Interior', 'grade': 'B'},
        {'name': 'Eksterior', 'grade': 'C'},
        {'name': 'Rangka', 'grade': 'B'},
        {'name': 'Mesin', 'grade': 'B'},
      ],
      'specs': [
        {'label': 'Merk', 'value': 'Yamaha'},
        {'label': 'Series', 'value': 'Aerox'},
        {'label': 'Tipe', 'value': '155 VVA'},
        {'label': 'Tahun Kendaraan', 'value': '2021'},
        {'label': 'Transmisi', 'value': 'Matic'},
        {'label': 'Kapasitas Mesin', 'value': '155 cc'},
        {'label': 'No Polisi', 'value': 'B 3312 PKL'},
        {'label': 'No Rangka', 'value': 'MH3SG4610MJ445566'},
        {'label': 'No Mesin', 'value': 'G3L8E-0445566'},
        {'label': 'Warna', 'value': 'Biru'},
        {'label': 'Kilometer', 'value': '18.250'},
        {'label': 'Bahan Bakar', 'value': 'Bensin'},
        {'label': 'Kondisi', 'value': '80%'},
        {'label': 'Tanggal STNK', 'value': '28-12-2026'},
      ],
      'documents': [
        {'name': 'BPKB Fisik', 'available': true},
        {'name': 'STNK Fisik', 'available': true},
        {'name': 'Faktur', 'available': false},
        {'name': 'Kuitansi', 'available': true},
        {'name': 'KTP Pemilik', 'available': true},
      ],
      'description': 'Body samping baret, knalpot sudah diganti aftermarket.',
    },
    {
      'auction_id': 'AUC-MM2-005',
      'created_at': '2026-12-02T08:30:00+07:00',
      'product_id': 'MM2',
      'name': 'HONDA PCX 160 ABS 2022',
      'year': '2022',
      'price': 27500000,
      'condition_percent': 90,
      'location': 'Depok',
      'auction_start': '2026-12-16T13:00:00+07:00',
      'auction_end': '2026-12-16T15:00:00+07:00',
      'branch': {'code': 'DPK', 'name': 'Depok'},
      'unit_block': 'E',
      'pic': {'name': 'Nita', 'phone': '085711223344'},
      'image_urls': [_image('emas-auc-mm2-005-1'), _image('emas-auc-mm2-005-2'), _image('emas-auc-mm2-005-3'), _image('emas-auc-mm2-005-4'), _image('emas-auc-mm2-005-5')],
      'grades': [
        {'name': 'Interior', 'grade': 'A'},
        {'name': 'Eksterior', 'grade': 'B'},
        {'name': 'Rangka', 'grade': 'A'},
        {'name': 'Mesin', 'grade': 'B'},
      ],
      'specs': [
        {'label': 'Merk', 'value': 'Honda'},
        {'label': 'Series', 'value': 'PCX'},
        {'label': 'Tipe', 'value': '160 ABS'},
        {'label': 'Tahun Kendaraan', 'value': '2022'},
        {'label': 'Transmisi', 'value': 'Matic'},
        {'label': 'Kapasitas Mesin', 'value': '160 cc'},
        {'label': 'No Polisi', 'value': 'B 5543 WQA'},
        {'label': 'No Rangka', 'value': 'MH1KF2117NK334455'},
        {'label': 'No Mesin', 'value': 'KF21E-1334455'},
        {'label': 'Warna', 'value': 'Putih'},
        {'label': 'Kilometer', 'value': '15.600'},
        {'label': 'Bahan Bakar', 'value': 'Bensin'},
        {'label': 'Kondisi', 'value': '90%'},
        {'label': 'Tanggal STNK', 'value': '02-05-2027'},
      ],
      'documents': [
        {'name': 'BPKB Fisik', 'available': true},
        {'name': 'STNK Fisik', 'available': true},
        {'name': 'Faktur', 'available': true},
        {'name': 'Kuitansi', 'available': true},
        {'name': 'KTP Pemilik', 'available': true},
      ],
      'description': 'Servis rutin, smart key lengkap.',
    },
    {
      'auction_id': 'AUC-MM2-006',
      'created_at': '2026-11-24T12:00:00+07:00',
      'product_id': 'MM2',
      'name': 'SUZUKI NEX II 2020',
      'year': '2020',
      'price': 8500000,
      'condition_percent': 70,
      'location': 'Bogor',
      // Sudah selesai → tidak tampil di daftar; detail tampil "Lelang Selesai".
      'auction_start': '2026-12-03T10:00:00+07:00',
      'auction_end': '2026-12-03T12:00:00+07:00',
      'branch': {'code': 'BGR', 'name': 'Bogor'},
      'unit_block': 'F',
      'pic': {'name': 'Bayu', 'phone': '081212341234'},
      'image_urls': [_image('emas-auc-mm2-006-1'), _image('emas-auc-mm2-006-2'), _image('emas-auc-mm2-006-3'), _image('emas-auc-mm2-006-4'), _image('emas-auc-mm2-006-5')],
      'grades': [
        {'name': 'Interior', 'grade': 'C'},
        {'name': 'Eksterior', 'grade': 'C'},
        {'name': 'Rangka', 'grade': 'B'},
        {'name': 'Mesin', 'grade': 'C'},
      ],
      'specs': [
        {'label': 'Merk', 'value': 'Suzuki'},
        {'label': 'Series', 'value': 'Nex'},
        {'label': 'Tipe', 'value': 'II'},
        {'label': 'Tahun Kendaraan', 'value': '2020'},
        {'label': 'Transmisi', 'value': 'Bebek'},
        {'label': 'Kapasitas Mesin', 'value': '115 cc'},
        {'label': 'No Polisi', 'value': 'F 6655 QWE'},
        {'label': 'No Rangka', 'value': 'MH8DE11ALLJ221100'},
        {'label': 'No Mesin', 'value': 'F4A1-ID221100'},
        {'label': 'Warna', 'value': 'Hitam'},
        {'label': 'Kilometer', 'value': '33.480'},
        {'label': 'Bahan Bakar', 'value': 'Bensin'},
        {'label': 'Kondisi', 'value': '70%'},
        {'label': 'Tanggal STNK', 'value': '17-08-2026'},
      ],
      'documents': [
        {'name': 'BPKB Fisik', 'available': true},
        {'name': 'STNK Fisik', 'available': false},
        {'name': 'Faktur', 'available': true},
        {'name': 'Kuitansi', 'available': false},
        {'name': 'KTP Pemilik', 'available': true},
      ],
      'description': 'Pemakaian harian, rem belakang perlu diservis.',
    },
  ];

  /// Lelang yang jadwalnya relatif terhadap sekarang (agar selalu ada yang
  /// berlangsung saat dicoba): `live` = mulai 1 jam lalu; selain itu hari+N jam H.
  /// Lelang lain memakai `auction_start` / `auction_end` tetap di data.
  static const _relativeSchedules = {
    'AUC-MM4-001': (live: true, day: 0, hour: 0),
    'AUC-MM4-003': (live: false, day: 1, hour: 10),
    'AUC-MM4-004': (live: false, day: 2, hour: 13),
    'AUC-MM4-005': (live: false, day: 4, hour: 10),
    'AUC-MM2-001': (live: true, day: 0, hour: 0),
    'AUC-MM2-002': (live: false, day: 1, hour: 13),
    'AUC-MM2-003': (live: false, day: 3, hour: 10),
  };

  List<MockRoute> get routes {
    _launchedAtValue ??= DateTime.now(); // mulai hitung jadwal demo saat mock didaftarkan (app start)
    return [
        MockRoute.get(AuctionEndpoints.auctions, _list),
        MockRoute.get(AuctionEndpoints.auctionDetail, _detail),
        MockRoute.post(AuctionEndpoints.nplVerify, _verifyNpl),
      ];
  }

  /// Info lelang untuk room mock live auction (disambungkan di `mock_module`),
  /// agar nama, harga & jadwal di socket sama dengan REST. `null` bila tidak ada.
  static ({String name, String year, int basePrice, String location, DateTime startAt, DateTime endAt})?
      liveRoomInfo(String auctionId) {
    final item = _auctions.where((a) => a['auction_id'] == auctionId).firstOrNull;
    if (item == null) return null;
    final (start, end) = _scheduleOf(item, DateTime.now());
    return (
      name: item['name'] as String,
      year: item['year'] as String,
      basePrice: item['price'] as int,
      location: 'Mega Finance ${item['location']}',
      startAt: start,
      endAt: end,
    );
  }

  /// Jadwal satu lelang (durasi relatif 3 jam).
  /// Lelang untuk mencoba akhir lelang: berlangsung sejak 30 menit sebelum
  /// aplikasi dibuka dan berakhir [_demoEndingAfterLaunch] setelahnya
  /// (banner "segera berakhir" di 15 detik terakhir, lalu `auction_ended`).
  static const _demoEndingAuctionId = 'AUC-MM4-002';
  static const _demoEndingAfterLaunch = Duration(minutes: 3);

  /// Waktu mock pertama kali dipakai (≈ aplikasi dibuka); tetap selama app hidup.
  static DateTime? _launchedAtValue;
  static DateTime get _launchedAt => _launchedAtValue ??= DateTime.now();

  static (DateTime, DateTime) _scheduleOf(Map<String, dynamic> item, DateTime now) {
    if (item['auction_id'] == _demoEndingAuctionId) {
      return (_launchedAt.subtract(const Duration(minutes: 30)), _launchedAt.add(_demoEndingAfterLaunch));
    }
    final r = _relativeSchedules[item['auction_id']];
    if (r == null) {
      return (
        DateTime.parse(item['auction_start'] as String).toLocal(),
        DateTime.parse(item['auction_end'] as String).toLocal(),
      );
    }
    final start = r.live
        ? DateTime(now.year, now.month, now.day, now.hour).subtract(const Duration(hours: 1))
        : DateTime(now.year, now.month, now.day).add(Duration(days: r.day, hours: r.hour));
    return (start, start.add(const Duration(hours: 3)));
  }

  static String _statusAt(DateTime start, DateTime end, DateTime now) =>
      now.isBefore(start) ? 'upcoming' : (now.isBefore(end) ? 'live' : 'ended');

  /// ISO 8601 dengan offset zona lokal, mis. `2026-12-07T15:00:00+07:00`.
  static String _iso(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    final offset = t.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final abs = offset.abs();
    return '${t.year}-${two(t.month)}-${two(t.day)}T${two(t.hour)}:${two(t.minute)}:00'
        '$sign${two(abs.inHours)}:${two(abs.inMinutes % 60)}';
  }

  MockResponse _list(MockRequest req) {
    var productId = req.query['product_id']?.toString().trim() ?? '';
    if (productId == 'all') productId = '';
    final page = (int.tryParse(req.query['page']?.toString() ?? '') ?? 1).clamp(1, 1 << 20);
    final perPage = (int.tryParse(req.query['per_page']?.toString() ?? '') ?? 10).clamp(1, 50);
    final statusFilter = req.query['status']?.toString().trim() ?? '';
    final q = req.query['q']?.toString().trim().toLowerCase() ?? '';
    final sort = req.query['sort']?.toString().trim() ?? '';
    final minPrice = int.tryParse(req.query['min_price']?.toString() ?? '');
    final maxPrice = int.tryParse(req.query['max_price']?.toString() ?? '');
    final now = DateTime.now();
    final items = <Map<String, dynamic>>[];
    for (final a in _auctions) {
      if (productId.isNotEmpty && a['product_id'] != productId) continue;
      final (start, end) = _scheduleOf(a, now);
      final status = _statusAt(start, end, now);
      // Hanya lelang akan datang / berlangsung; yang selesai tidak dikirim.
      if (status == 'ended') continue;
      if (statusFilter.isNotEmpty && status != statusFilter) continue;
      final price = a['price'] as int;
      if (minPrice != null && price < minPrice) continue;
      if (maxPrice != null && price > maxPrice) continue;
      if (q.isNotEmpty &&
          !(a['name'] as String).toLowerCase().contains(q) &&
          !(a['location'] as String).toLowerCase().contains(q)) {
        continue;
      }
      items.add({
        'auction_id': a['auction_id'],
        'product_id': a['product_id'],
        'name': a['name'],
        'price': a['price'],
        'location': a['location'],
        'branch': a['branch'],
        'start_at': _iso(start),
        'end_at': _iso(end),
        'status': status,
        'image_url': (a['image_urls'] as List).first,
        'created_at': a['created_at'],
      });
    }
    int byString(String key, Map<String, dynamic> a, Map<String, dynamic> b) =>
        (a[key] as String).compareTo(b[key] as String);
    items.sort(switch (sort) {
      'newest' => (a, b) => byString('created_at', b, a),
      'lowest_price' => (a, b) => (a['price'] as int).compareTo(b['price'] as int),
      'highest_price' => (a, b) => (b['price'] as int).compareTo(a['price'] as int),
      // Default: jadwal terdekat dulu (yang berlangsung otomatis di atas).
      _ => (a, b) => byString('start_at', a, b),
    });
    return MockResponse.ok(
      {
        'items': items.skip((page - 1) * perPage).take(perPage).toList(),
        'pagination': PaginationModel.toJsonFor(page: page, perPage: perPage, total: items.length),
      },
      delay: _delay,
    );
  }

  /// NPL mock (8 digit):
  /// - `12345678` → valid untuk lelang mana pun yang sedang berlangsung
  /// - `87654321` → terdaftar untuk lelang lain → `NPL_NOT_FOR_AUCTION`
  /// - `11112222` → sudah dipakai menang di lelang lain → `NPL_USED`
  /// - lainnya → `NPL_NOT_FOUND`
  static const validNpl = '12345678';
  static const otherAuctionNpl = '87654321';
  static const usedNpl = '11112222';

  /// Lelang yang sudah diikuti (NPL terverifikasi) → `my_participation`.
  /// Mock satu pengguna; backend menyimpannya per user.
  static final _participations = <String, ({String npl, DateTime joinedAt})>{};

  MockResponse _verifyNpl(MockRequest req) {
    final auctionId = req.pathParams['auction_id'] ?? '';
    final npl = req.body['npl_number']?.toString().trim() ?? '';
    MockResponse invalid(String code, String message) => MockResponse.error(
          422,
          message,
          code: code,
          errors: {
            'npl_number': [message],
          },
          delay: _delay,
        );

    final item = _auctions.where((a) => a['auction_id'] == auctionId).firstOrNull;
    if (item == null) return MockResponse.error(404, 'Lelang tidak ditemukan', delay: _delay);
    final now = DateTime.now();
    final (start, end) = _scheduleOf(item, now);
    if (_statusAt(start, end, now) != 'live') {
      return MockResponse.error(422, 'Lelang sedang tidak berlangsung', code: 'AUCTION_NOT_LIVE', delay: _delay);
    }

    if (!RegExp(r'^\d{8}$').hasMatch(npl)) return invalid('NPL_INVALID_FORMAT', 'Nomor NPL harus 8 digit angka');
    if (npl == otherAuctionNpl) return invalid('NPL_NOT_FOR_AUCTION', 'Nomor NPL tidak berlaku untuk lelang ini');
    if (npl == usedNpl) return invalid('NPL_USED', 'Nomor NPL sudah digunakan');
    if (npl != validNpl && !(isPurchasedNpl?.call(npl) ?? false)) {
      return invalid('NPL_NOT_FOUND', 'Nomor NPL tidak ditemukan');
    }

    final deposit = item['product_id'] == productCar ? 5000000 : 1000000;
    _participations[auctionId] ??= (npl: npl, joinedAt: now);
    return MockResponse.ok({'auction_id': auctionId, 'npl_number': npl, 'deposit': deposit}, delay: _delay);
  }

  MockResponse _detail(MockRequest req) {
    final item = _auctions.where((a) => a['auction_id'] == req.pathParams['auction_id']).firstOrNull;
    if (item == null) return MockResponse.error(404, 'Lelang tidak ditemukan', delay: _delay);

    final now = DateTime.now();
    final (start, end) = _scheduleOf(item, now);

    return MockResponse.ok(
      {
        ...item,
        'start_at': _iso(start),
        'end_at': _iso(end),
        'status': _statusAt(start, end, now),
        'base_price': item['price'],
        'ppn_percent': 10,
        'admin_fee': _adminFee,
        'notes': _notes,
        'my_participation': switch (_participations[item['auction_id']]) {
          final p? => {'npl_number': p.npl, 'joined_at': _iso(p.joinedAt)},
          null => null,
        },
      }
        ..remove('price')
        ..remove('auction_start')
        ..remove('auction_end'),
      delay: _delay,
    );
  }
}
