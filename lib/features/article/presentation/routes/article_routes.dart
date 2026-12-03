import 'package:go_router/go_router.dart';

import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/features/article/presentation/pages/article_detail_page.dart';
import 'package:emas/features/article/presentation/pages/article_list_page.dart';

/// Route fitur artikel. Digabungkan oleh `AppRouter`.
final List<RouteBase> articleRoutes = [
  GoRoute(
    path: AppRoutes.articleList,
    name: 'article-list',
    builder: (context, state) => const ArticleListPage(),
  ),
  GoRoute(
    path: AppRoutes.articleDetail,
    name: 'article-detail',
    builder: (context, state) => ArticleDetailPage(articleId: state.pathParameters['id'] ?? ''),
  ),
];
