import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/core/network/models/pagination_model.dart';
import 'package:emas/features/article/data/datasources/article_endpoints.dart';

/// Backend palsu untuk artikel. Dipakai selama `AppConfig.useMock`.
///
/// - `GET /articles?page=1&per_page=10` → artikel terbaru tanpa `content` (urut
///   `published_at` terbaru) + `pagination` {page, per_page, total, has_more};
///   25 artikel (8 lengkap + 17 tambahan untuk mencoba pagination)
/// - `GET /articles/{id}` → artikel lengkap; id tidak dikenal → 404
///   `ARTICLE_NOT_FOUND`
class ArticleMockApi {
  /// Gambar dari layanan publik (picsum.photos); `seed` membuat gambar tiap
  /// artikel tetap sama. Ganti dengan URL asli saat backend tersedia.
  static String _image(String seed) => 'https://picsum.photos/seed/$seed/800/500';

  static final List<Map<String, dynamic>> _articles = [..._baseArticles, ..._extraArticles()];

  /// 17 artikel tambahan (article-9 … article-25), mundur seminggu sekali
  /// dari 29 Sep 2026, agar halaman 2 & 3 terisi.
  static List<Map<String, dynamic>> _extraArticles() {
    const topics = [
      ('INFO', 'Mengenal Status Lelang: Berlangsung dan Akan Datang'),
      ('PANDUAN', 'Langkah Setor Deposit Sebelum Ikut Lelang'),
      ('FINANSIAL', 'Menghitung Total Biaya Saat Menang Lelang'),
      ('TIPS', 'Memilih Motor Bekas Lelang untuk Harian'),
      ('INFO', 'Jadwal Lelang Akhir Tahun di Cabang Mega Finance'),
      ('PANDUAN', 'Proses Balik Nama Kendaraan Hasil Lelang'),
      ('TIPS', 'Strategi Menawar di Detik-Detik Terakhir'),
      ('FINANSIAL', 'Untung Rugi Membeli Aset NPL'),
      ('INFO', 'Fitur Baru: Notifikasi Lelang Favorit'),
      ('TIPS', 'Cek Fisik Mobil Lelang Saat Open House'),
      ('PANDUAN', 'Mengurus Pengambilan Unit Setelah Pelunasan'),
      ('FINANSIAL', 'Pajak Kendaraan yang Perlu Diperhatikan'),
      ('TIPS', 'Mengenali Tanda Kendaraan Bekas Banjir'),
      ('INFO', 'Mengenal Grade Interior, Eksterior, dan Mesin'),
      ('PANDUAN', 'Verifikasi Akun EMAS dalam 5 Menit'),
      ('TIPS', 'Menentukan Batas Harga Maksimal Saat Menawar'),
      ('TIPS', 'Kapan Waktu Terbaik Membeli Mobil Lelang?'),
    ];
    final start = DateTime(2026, 9, 29, 9);
    return [
      for (var i = 0; i < topics.length; i++)
        {
          'id': 'article-${i + 9}',
          'category': topics[i].$1,
          'title': topics[i].$2,
          'summary': 'Ringkasan singkat tentang ${topics[i].$2.toLowerCase()}.',
          'image_url': _image('emas-article-${i + 9}'),
          'author': 'Tim EMAS',
          'published_at': start.subtract(Duration(days: 7 * i)).toIso8601String(),
          'read_minutes': 3 + i % 4,
          'content': '${topics[i].$2} adalah topik yang sering ditanyakan pengguna EMAS.\n\n'
              'Artikel ini adalah contoh data mock untuk mencoba pagination halaman artikel.',
        },
    ];
  }

  static final List<Map<String, dynamic>> _baseArticles = [
    {
      'id': 'article-1',
      'category': 'TIPS',
      'title': 'Tips Aman Ikut Lelang Kendaraan Online untuk Pemula',
      'summary': 'Langkah sederhana yang perlu kamu lakukan sebelum mulai menawar kendaraan di lelang online.',
      'image_url': _image('emas-article-1'),
      'author': 'Tim EMAS',
      'published_at': '2026-11-28T09:00:00.000',
      'read_minutes': 5,
      'content': 'Lelang online membuka kesempatan mendapatkan kendaraan dengan harga menarik. '
          'Agar pengalaman pertamamu lancar, ada beberapa hal yang perlu disiapkan sebelum menawar.\n\n'
          'Pertama, pastikan akunmu sudah terverifikasi. Verifikasi akun diperlukan agar kamu bisa '
          'menyetor deposit dan mengikuti lelang.\n\n'
          'Kedua, pelajari detail unit dengan teliti: tahun pembuatan, kelengkapan dokumen, dan catatan '
          'kondisi. Bila tersedia jadwal open house, manfaatkan untuk melihat unit secara langsung.\n\n'
          'Ketiga, tentukan batas harga maksimal sebelum lelang dimulai. Hitung juga biaya tambahan '
          'seperti biaya administrasi dan pajak agar tidak melebihi anggaran.\n\n'
          'Terakhir, ikuti lelang tepat waktu dan pastikan koneksi internet stabil selama sesi berlangsung.',
    },
    {
      'id': 'article-2',
      'category': 'FINANSIAL',
      'title': 'Mengenal Aset NPL dan Peluangnya bagi Pembeli',
      'summary': 'Apa itu aset NPL, bagaimana prosesnya, dan apa yang perlu diperhatikan sebelum membeli.',
      'image_url': _image('emas-article-2'),
      'author': 'Tim EMAS',
      'published_at': '2026-11-20T10:30:00.000',
      'read_minutes': 4,
      'content': 'Aset NPL (non-performing loan) adalah aset jaminan dari pembiayaan yang tidak lagi '
          'berjalan lancar. Aset ini kemudian dijual kembali melalui proses yang transparan.\n\n'
          'Bagi pembeli, aset NPL sering ditawarkan dengan harga yang kompetitif dibandingkan harga pasar. '
          'Namun, tetap penting untuk memeriksa kondisi fisik dan kelengkapan dokumen.\n\n'
          'Di aplikasi EMAS, kamu bisa melihat daftar aset NPL beserta informasi detailnya, lalu '
          'mengajukan pembelian langsung dari aplikasi.',
    },
    {
      'id': 'article-3',
      'category': 'EDUKASI',
      'title': 'Cara Membaca Laporan Kondisi Kendaraan Lelang',
      'summary': 'Panduan memahami istilah dan nilai pada laporan inspeksi kendaraan.',
      'image_url': _image('emas-article-3'),
      'author': 'Tim EMAS',
      'published_at': '2026-11-12T08:15:00.000',
      'read_minutes': 6,
      'content': 'Setiap unit lelang dilengkapi laporan kondisi yang merangkum hasil inspeksi. '
          'Laporan ini membantu kamu menilai unit tanpa harus memeriksanya sendiri.\n\n'
          'Perhatikan bagian mesin, rangka, kelistrikan, dan interior. Nilai yang lebih tinggi menandakan '
          'kondisi yang lebih baik.\n\n'
          'Catatan tambahan dari inspektur, misalnya bekas perbaikan atau komponen yang perlu diganti, '
          'sebaiknya ikut diperhitungkan saat menentukan harga tawaran.',
    },
    {
      'id': 'article-4',
      'category': 'FINANSIAL',
      'title': 'Atur Anggaran Sebelum Menawar: Hitung Biaya Tambahan',
      'summary': 'Biaya apa saja yang perlu diperhitungkan selain harga akhir lelang.',
      'image_url': _image('emas-article-4'),
      'author': 'Tim EMAS',
      'published_at': '2026-11-05T13:00:00.000',
      'read_minutes': 3,
      'content': 'Harga akhir lelang bukan satu-satunya biaya yang perlu disiapkan. '
          'Ada beberapa komponen lain yang sering terlewat.\n\n'
          'Contohnya biaya administrasi, pajak kendaraan, dan biaya balik nama. '
          'Siapkan juga dana untuk perawatan awal setelah unit diterima.\n\n'
          'Dengan menghitung semuanya di awal, kamu bisa menawar dengan lebih percaya diri.',
    },
    {
      'id': 'article-5',
      'category': 'TIPS',
      'title': '5 Kesalahan yang Sering Dilakukan Peserta Lelang Baru',
      'summary': 'Hindari kesalahan umum ini agar tidak menyesal setelah memenangkan lelang.',
      'image_url': _image('emas-article-5'),
      'author': 'Tim EMAS',
      'published_at': '2026-10-29T09:00:00.000',
      'read_minutes': 4,
      'content': 'Peserta lelang baru sering terburu-buru menawar tanpa memeriksa detail unit. Padahal informasi kondisi dan dokumen sangat menentukan nilai kendaraan.\n\nKesalahan lain adalah tidak menetapkan batas harga, terbawa suasana, dan lupa menghitung biaya tambahan.\n\nLuangkan waktu untuk riset dan disiplin pada anggaran yang sudah kamu tetapkan.',
    },
    {
      'id': 'article-6',
      'category': 'EDUKASI',
      'title': 'Apa Itu Deposit Lelang dan Kapan Dikembalikan?',
      'summary': 'Penjelasan singkat fungsi deposit dan proses pengembaliannya.',
      'image_url': _image('emas-article-6'),
      'author': 'Tim EMAS',
      'published_at': '2026-10-21T14:00:00.000',
      'read_minutes': 3,
      'content': 'Deposit lelang adalah dana jaminan yang disetor sebelum ikut menawar. Deposit menunjukkan keseriusan peserta.\n\nJika tidak memenangkan lelang, deposit dikembalikan ke rekening yang terdaftar. Jika menang, deposit diperhitungkan sebagai bagian dari pembayaran.',
    },
    {
      'id': 'article-7',
      'category': 'FINANSIAL',
      'title': 'Membandingkan Harga Lelang dengan Harga Pasar',
      'summary': 'Cara cepat menilai apakah harga lelang benar-benar menguntungkan.',
      'image_url': _image('emas-article-7'),
      'author': 'Tim EMAS',
      'published_at': '2026-10-14T10:00:00.000',
      'read_minutes': 5,
      'content': 'Sebelum menawar, cari referensi harga pasar untuk tipe dan tahun yang sama. Situs jual beli kendaraan bisa menjadi acuan awal.\n\nKurangi harga pasar dengan perkiraan biaya perbaikan dan biaya tambahan. Hasilnya adalah batas wajar harga tawaran kamu.',
    },
    {
      'id': 'article-8',
      'category': 'TIPS',
      'title': 'Persiapan Dokumen Setelah Memenangkan Lelang',
      'summary': 'Dokumen apa saja yang perlu disiapkan untuk proses serah terima unit.',
      'image_url': _image('emas-article-8'),
      'author': 'Tim EMAS',
      'published_at': '2026-10-06T08:30:00.000',
      'read_minutes': 4,
      'content': 'Setelah dinyatakan menang, segera lakukan pelunasan sesuai batas waktu. Simpan bukti pembayaran dengan baik.\n\nSiapkan KTP dan dokumen pendukung lain untuk proses serah terima serta balik nama kendaraan.',
    },
  ];

  List<MockRoute> get routes => [
        MockRoute.get(ArticleEndpoints.list, _list),
        MockRoute.get(ArticleEndpoints.detail, _detail),
      ];

  MockResponse _list(MockRequest req) {
    final page = (int.tryParse('${req.query['page'] ?? ''}') ?? 1).clamp(1, 1 << 20);
    final perPage = (int.tryParse('${req.query['per_page'] ?? ''}') ?? 10).clamp(1, 50);
    final sorted = [..._articles]
      ..sort((a, b) => (b['published_at'] as String).compareTo(a['published_at'] as String));
    final items = [
      for (final article in sorted.skip((page - 1) * perPage).take(perPage)) {...article}..remove('content'),
    ];
    return MockResponse.ok({
      'items': items,
      'pagination': PaginationModel.toJsonFor(page: page, perPage: perPage, total: sorted.length),
    });
  }

  MockResponse _detail(MockRequest req) {
    final id = req.pathParams['id'];
    for (final article in _articles) {
      if (article['id'] == id) return MockResponse.ok(article);
    }
    return MockResponse.error(404, 'Artikel tidak ditemukan', code: 'ARTICLE_NOT_FOUND');
  }
}
