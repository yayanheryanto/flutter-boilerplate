import 'package:emas/core/network/mock/mock_api.dart';
import 'package:emas/features/article/data/datasources/article_endpoints.dart';

/// Backend palsu untuk artikel. Dipakai selama `AppConfig.useMock`.
///
/// - `GET /articles?limit=3` → artikel terbaru tanpa `content` (urut
///   `published_at` terbaru); `limit` opsional
/// - `GET /articles/{id}` → artikel lengkap; id tidak dikenal → 404
///   `ARTICLE_NOT_FOUND`
class ArticleMockApi {
  /// Gambar dari layanan publik (picsum.photos); `seed` membuat gambar tiap
  /// artikel tetap sama. Ganti dengan URL asli saat backend tersedia.
  static String _image(String seed) => 'https://picsum.photos/seed/$seed/800/500';

  static final List<Map<String, dynamic>> _articles = [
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
  ];

  List<MockRoute> get routes => [
        MockRoute.get(ArticleEndpoints.list, _list),
        MockRoute.get(ArticleEndpoints.detail, _detail),
      ];

  MockResponse _list(MockRequest req) {
    final limit = int.tryParse('${req.query['limit'] ?? ''}');
    final sorted = [..._articles]
      ..sort((a, b) => (b['published_at'] as String).compareTo(a['published_at'] as String));
    final items = [
      for (final article in limit == null ? sorted : sorted.take(limit))
        {...article}..remove('content'),
    ];
    return MockResponse.ok({'items': items});
  }

  MockResponse _detail(MockRequest req) {
    final id = req.pathParams['id'];
    for (final article in _articles) {
      if (article['id'] == id) return MockResponse.ok(article);
    }
    return MockResponse.error(404, 'Artikel tidak ditemukan', code: 'ARTICLE_NOT_FOUND');
  }
}
