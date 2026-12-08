import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/auction/data/datasources/auction_endpoints.dart';

/// Mock lelang.
///
/// `GET /auctions?product_id=`:
/// - hanya lelang akan datang / sedang berlangsung (yang selesai tidak dikirim),
///   sama seperti Ikut Lelang: `MM4` → 6 mobil, `MM2` → 5 motor (AUC-MM2-006 selesai)
/// - tanpa `product_id` → semua; `product_id` lain → `[]` ("Belum ada lelang saat ini")
///
/// `GET /auctions/{auction_id}` → detail lengkap (foto, kondisi, info lelang,
/// grade, detail barang, dokumen, deskripsi, keterangan tambahan); id tidak
/// dikenal → 404.
///
/// `GET /auction-sessions?product_id=` (halaman Ikut Lelang):
/// - `MM4` → 2 berlangsung + 3 akan datang, `MM2` → 1 berlangsung + 2 akan datang
/// - jam dibuat relatif terhadap sekarang agar status selalu masuk akal;
///   status dihitung "server" dan sesi yang sudah selesai tidak dikirim
/// - `GET /auctions/{auction_id}` menyertakan `status`; lelang yang terhubung
///   ke sesi memakai jadwal sesi tersebut
/// - tiap sesi membawa `auction_id` & `image_url` (foto utama lelang itu)
///   → membuka `GET /auctions/{auction_id}`
/// - `product_id` kosong → 400; lainnya → `[]`
class AuctionMockApi {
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

  static final List<Map<String, dynamic>> _auctions = [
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

  /// Template sesi: `live` = sedang berjalan; selain itu `(hari ke depan, jam)`.
  static const _sessionTemplates = [
    (id: 'SES-MM4-001', auctionId: 'AUC-MM4-001', productId: productCar, branchCode: 'FTW', branchName: 'Mega Finance Fatmawati', live: true, day: 0, hour: 0),
    (id: 'SES-MM4-002', auctionId: 'AUC-MM4-002', productId: productCar, branchCode: 'BKS', branchName: 'Mega Finance Bekasi', live: true, day: 0, hour: 0),
    (id: 'SES-MM4-003', auctionId: 'AUC-MM4-003', productId: productCar, branchCode: 'BGR', branchName: 'Mega Finance Bogor', live: false, day: 1, hour: 10),
    (id: 'SES-MM4-004', auctionId: 'AUC-MM4-004', productId: productCar, branchCode: 'TNG', branchName: 'Mega Finance Tangerang', live: false, day: 2, hour: 13),
    (id: 'SES-MM4-005', auctionId: 'AUC-MM4-005', productId: productCar, branchCode: 'FTW', branchName: 'Mega Finance Fatmawati', live: false, day: 4, hour: 10),
    (id: 'SES-MM2-001', auctionId: 'AUC-MM2-001', productId: productMotorcycle, branchCode: 'DPK', branchName: 'Mega Finance Depok', live: true, day: 0, hour: 0),
    (id: 'SES-MM2-002', auctionId: 'AUC-MM2-002', productId: productMotorcycle, branchCode: 'BKS', branchName: 'Mega Finance Bekasi', live: false, day: 1, hour: 13),
    (id: 'SES-MM2-003', auctionId: 'AUC-MM2-003', productId: productMotorcycle, branchCode: 'CBR', branchName: 'Mega Finance Cibubur', live: false, day: 3, hour: 10),
  ];

  static const _productNames = {productCar: 'Mobil', productMotorcycle: 'Motor'};

  List<MockRoute> get routes => [
        MockRoute.get(AuctionEndpoints.auctions, _list),
        MockRoute.get(AuctionEndpoints.auctionDetail, _detail),
        MockRoute.get(AuctionEndpoints.auctionSessions, _sessions),
      ];

  MockResponse _sessions(MockRequest req) {
    final productId = req.query['product_id']?.toString().trim() ?? '';
    if (productId.isEmpty) {
      return MockResponse.error(400, 'product_id wajib diisi', delay: _delay);
    }

    final now = DateTime.now();
    final sessions = <Map<String, dynamic>>[];
    for (final t in _sessionTemplates.where((t) => t.productId == productId)) {
      final (start, end) = _sessionSchedule(t, now);
      if (!end.isAfter(now)) continue; // sudah selesai → tidak dikirim
      sessions.add({
        'session_id': t.id,
        'auction_id': t.auctionId,
        'product_id': t.productId,
        'product_name': _productNames[t.productId],
        'branch': {'code': t.branchCode, 'name': t.branchName},
        'start_at': _iso(start),
        'end_at': _iso(end),
        'status': _statusAt(start, end, now),
        // Foto utama lelang yang dibuka kartu ini.
        'image_url': (_auctions.firstWhere((a) => a['auction_id'] == t.auctionId)['image_urls'] as List).first,
      });
    }
    // Berlangsung dulu, lalu yang paling dekat waktunya.
    sessions.sort((a, b) {
      final byStatus = (a['status'] == 'live' ? 0 : 1).compareTo(b['status'] == 'live' ? 0 : 1);
      return byStatus != 0 ? byStatus : (a['start_at'] as String).compareTo(b['start_at'] as String);
    });
    return MockResponse.ok(sessions, delay: _delay);
  }

  /// Jadwal sesi relatif terhadap [now]: berlangsung = mulai 1 jam lalu;
  /// akan datang = hari+N jam H. Durasi 3 jam.
  static (DateTime, DateTime) _sessionSchedule(
    ({String id, String auctionId, String productId, String branchCode, String branchName, bool live, int day, int hour}) t,
    DateTime now,
  ) {
    final start = t.live
        ? DateTime(now.year, now.month, now.day, now.hour).subtract(const Duration(hours: 1))
        : DateTime(now.year, now.month, now.day).add(Duration(days: t.day, hours: t.hour));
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

  /// Jadwal satu lelang: ikut jadwal sesi bila terhubung ke sesi Ikut Lelang
  /// (agar sama dengan kartunya), selain itu jadwal tetap di data.
  static (DateTime, DateTime) _scheduleOf(Map<String, dynamic> item, DateTime now) {
    final session = _sessionTemplates.where((t) => t.auctionId == item['auction_id']).firstOrNull;
    if (session != null) return _sessionSchedule(session, now);
    return (
      DateTime.parse(item['auction_start'] as String).toLocal(),
      DateTime.parse(item['auction_end'] as String).toLocal(),
    );
  }

  MockResponse _list(MockRequest req) {
    final productId = req.query['product_id']?.toString().trim() ?? '';
    final now = DateTime.now();
    final items = [
      for (final a in _auctions)
        if (productId.isEmpty || a['product_id'] == productId)
          // Hanya lelang yang akan datang / sedang berlangsung (yang selesai disembunyikan).
          if (_scheduleOf(a, now) case (final start, final end) when end.isAfter(now)) (item: a, start: start),
    ];
    return MockResponse.ok(
      [
        for (final (:item, :start) in items)
          {
            'auction_id': item['auction_id'],
            'product_id': item['product_id'],
            'name': item['name'],
            'price': item['price'],
            'location': item['location'],
            'auction_date': _iso(start),
            'image_url': (item['image_urls'] as List).first,
            'created_at': item['created_at'],
          },
      ],
      delay: _delay,
    );
  }

  MockResponse _detail(MockRequest req) {
    final item = _auctions.where((a) => a['auction_id'] == req.pathParams['auction_id']).firstOrNull;
    if (item == null) return MockResponse.error(404, 'Lelang tidak ditemukan', delay: _delay);

    final now = DateTime.now();
    final (start, end) = _scheduleOf(item, now);

    return MockResponse.ok(
      {
        ...item,
        'auction_start': _iso(start),
        'auction_end': _iso(end),
        'status': _statusAt(start, end, now),
        'base_price': item['price'],
        'ppn_percent': 10,
        'admin_fee': _adminFee,
        'notes': _notes,
      }..remove('price'),
      delay: _delay,
    );
  }
}
