import 'package:intl/intl.dart';

import 'package:emas/features/article/domain/entities/article.dart';

/// "5 Juli 2026 · baca 5 menit" untuk kartu & detail artikel.
String articleMetaLabel(Article article) {
  final parts = [
    if (article.publishedAt != null) DateFormat('d MMMM yyyy', 'id_ID').format(article.publishedAt!),
    if (article.readMinutes > 0) 'baca ${article.readMinutes} menit',
  ];
  return parts.join(' · ');
}
