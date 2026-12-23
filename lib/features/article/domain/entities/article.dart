import 'package:equatable/equatable.dart';

class Article extends Equatable {
  final String id;

  /// Kategori singkat, mis. "FINANSIAL".
  final String category;
  final String title;

  /// Ringkasan 1–2 kalimat (tidak ditampilkan di kartu dashboard).
  final String summary;
  final String imageUrl;
  final String author;
  final DateTime? publishedAt;

  /// Estimasi waktu baca (menit).
  final int readMinutes;

  /// Isi lengkap; paragraf dipisah baris kosong (`\n\n`). Bisa kosong di
  /// daftar.
  final String content;

  const Article({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.imageUrl,
    required this.author,
    required this.publishedAt,
    required this.readMinutes,
    this.content = '',
  });

  @override
  List<Object?> get props => [id, category, title, summary, imageUrl, author, publishedAt, readMinutes, content];
}

/// Satu halaman daftar artikel (`GET /articles?page=&per_page=`).
class ArticlePage extends Equatable {
  final List<Article> items;
  final int page;
  final int perPage;
  final int total;

  /// Masih ada halaman berikutnya.
  final bool hasMore;

  const ArticlePage({
    required this.items,
    required this.page,
    required this.perPage,
    required this.total,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [items, page, perPage, total, hasMore];
}
