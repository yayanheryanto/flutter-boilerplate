import 'package:emas/features/article/domain/entities/article.dart';

/// Isi `response` endpoint artikel (amplop `{reff_no, response}` sudah dibuka
/// `ApiEnvelopeInterceptor`).
///
/// ```json
/// {
///   "id": "article-1",
///   "category": "FINANSIAL",
///   "title": "Tips Aman Ikut Lelang Kendaraan Online",
///   "summary": "Langkah sederhana sebelum menawar…",
///   "image_url": "https://…/article1.jpg",
///   "author": "Tim EMAS",
///   "published_at": "2026-11-28T09:00:00.000",
///   "read_minutes": 5,
///   "content": "Paragraf 1…\n\nParagraf 2…"
/// }
/// ```
/// `content` hanya ada di detail (`GET /articles/{id}`).
class ArticleModel {
  final String id;
  final String category;
  final String title;
  final String summary;
  final String imageUrl;
  final String author;
  final DateTime? publishedAt;
  final int readMinutes;
  final String content;

  const ArticleModel({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.imageUrl,
    required this.author,
    required this.publishedAt,
    required this.readMinutes,
    required this.content,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) => ArticleModel(
        id: json['id'] as String,
        category: json['category'] as String? ?? '',
        title: json['title'] as String? ?? '',
        summary: json['summary'] as String? ?? '',
        imageUrl: json['image_url'] as String? ?? '',
        author: json['author'] as String? ?? '',
        publishedAt: DateTime.tryParse(json['published_at'] as String? ?? ''),
        readMinutes: (json['read_minutes'] as num?)?.toInt() ?? 0,
        content: json['content'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'title': title,
        'summary': summary,
        'image_url': imageUrl,
        'author': author,
        'published_at': publishedAt?.toIso8601String(),
        'read_minutes': readMinutes,
        'content': content,
      };

  Article toEntity() => Article(
        id: id,
        category: category,
        title: title,
        summary: summary,
        imageUrl: imageUrl,
        author: author,
        publishedAt: publishedAt,
        readMinutes: readMinutes,
        content: content,
      );
}

/// Isi `response` dari `GET ArticleEndpoints.list`:
/// `{ "items": [ {…artikel tanpa content…}, … ] }`.
/// `response` dari `GET /articles?page=&per_page=`:
/// `{ "items": [...], "page": 1, "per_page": 10, "total": 25, "has_more": true }`.
class ArticleListModel {
  final List<ArticleModel> items;
  final int page;
  final int perPage;
  final int total;
  final bool hasMore;

  const ArticleListModel({
    required this.items,
    required this.page,
    required this.perPage,
    required this.total,
    required this.hasMore,
  });

  factory ArticleListModel.fromJson(Map<String, dynamic> json) {
    final raw = (json['items'] as List<dynamic>?) ?? const [];
    final items = raw.map((e) => ArticleModel.fromJson(e as Map<String, dynamic>)).toList();
    final page = (json['page'] as num?)?.toInt() ?? 1;
    final perPage = (json['per_page'] as num?)?.toInt() ?? items.length;
    final total = (json['total'] as num?)?.toInt() ?? items.length;
    return ArticleListModel(
      items: items,
      page: page,
      perPage: perPage,
      total: total,
      hasMore: json['has_more'] as bool? ?? page * perPage < total,
    );
  }

  ArticlePage toEntity() => ArticlePage(
        items: items.map((e) => e.toEntity()).toList(growable: false),
        page: page,
        perPage: perPage,
        total: total,
        hasMore: hasMore,
      );
}
