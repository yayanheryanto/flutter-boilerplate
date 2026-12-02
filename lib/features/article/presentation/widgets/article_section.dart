import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:emas/core/constants/app_radius.dart';
import 'package:emas/core/constants/app_routes.dart';
import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/features/article/domain/entities/article.dart';
import 'package:emas/features/article/presentation/bloc/article_list/article_list_bloc.dart';
import 'package:emas/features/article/presentation/widgets/article_meta.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Bagian "Artikel" di tab Beranda: judul + daftar artikel terbaru.
///
/// Butuh [ArticleListBloc] di atasnya (disediakan `DashboardPage`).
class ArticleSection extends StatelessWidget {
  /// Jumlah artikel yang ditampilkan di dashboard.
  static const int dashboardLimit = 3;

  const ArticleSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ArticleListBloc, ArticleListState>(
      builder: (context, state) {
        // Tidak ada artikel → bagian disembunyikan seluruhnya.
        if (state is ArticleListLoaded && state.articles.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _ArticleHeader(),
            const AppSpacer.sm(),
            ...switch (state) {
              ArticleListLoading() => List.generate(dashboardLimit, (_) => const _ArticleCardSkeleton()),
              ArticleListFailure(:final message) => [
                  _ArticleError(
                    message: message,
                    onRetry: () => context
                        .read<ArticleListBloc>()
                        .add(const ArticleListRequested(limit: dashboardLimit)),
                  ),
                ],
              ArticleListLoaded(:final articles) => articles.map((a) => ArticleCard(article: a)),
            },
            const AppSpacer.lg(),
          ],
        );
      },
    );
  }
}

class _ArticleHeader extends StatelessWidget {
  const _ArticleHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacings.md),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primary500.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(Icons.article_rounded, size: 18, color: AppColors.primary500),
          ),
          const AppSpacer.sm(horizontal: true),
          const AppText('Artikel', variant: AppTextVariant.titleSmall, fontWeight: FontWeight.bold),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              // TODO: halaman daftar semua artikel.
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: AppText(
                'Lihat Semua',
                variant: AppTextVariant.bodySmall,
                fontWeight: FontWeight.w500,
                color: AppColors.info500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu artikel: gambar di kiri; kategori, judul, tanggal & waktu baca di kanan.
class ArticleCard extends StatelessWidget {
  /// Ukuran gambar sesuai desain Figma: 160 × 122, radius 10, scale crop.
  static const double _imageWidth = 160;
  static const double _imageHeight = 122;
  static const double _imageRadius = 10;

  /// Jarak vertikal tiap kartu (±24 pt antar kartu di desain).
  static const EdgeInsets _padding = EdgeInsets.symmetric(horizontal: AppSpacings.md, vertical: 12);

  final Article article;

  const ArticleCard({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push(AppRoutes.articleDetailPath(article.id)),
      child: Padding(
        padding: _padding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tag Hero sama dengan halaman detail → transisi gambar mulus.
            Hero(
              tag: 'article-image-${article.id}',
              child: AppImage(
                src: article.imageUrl,
                width: _imageWidth,
                height: _imageHeight,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(_imageRadius),
              ),
            ),
            const AppSpacer.sm(horizontal: true),
            // Tinggi kolom = tinggi gambar agar tanggal selalu di bawah,
            // sejajar dengan sisi bawah gambar.
            Expanded(
              child: SizedBox(
                height: _imageHeight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (article.category.isNotEmpty)
                      AppText(
                        article.category.toUpperCase(),
                        variant: AppTextVariant.labelSmall,
                        fontWeight: FontWeight.w700,
                        color: AppColors.info500,
                      ),
                    const AppSpacer.xxs(),
                    AppText(
                      article.title,
                      variant: AppTextVariant.bodyMedium,
                      fontWeight: FontWeight.w700,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    AppText(
                      articleMetaLabel(article),
                      variant: AppTextVariant.labelSmall,
                      color: AppColors.neutral500,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArticleCardSkeleton extends StatelessWidget {
  const _ArticleCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: ArticleCard._padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(
            width: ArticleCard._imageWidth,
            height: ArticleCard._imageHeight,
            borderRadius: ArticleCard._imageRadius,
          ),
          AppSpacer.sm(horizontal: true),
          Expanded(
            child: SizedBox(
              height: ArticleCard._imageHeight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 64, height: 10),
                  AppSpacer.xs(),
                  SkeletonBox(width: double.infinity, height: 14),
                  AppSpacer.xxs(),
                  SkeletonBox(width: 160, height: 14),
                  Spacer(),
                  SkeletonBox(width: 120, height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ArticleError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacings.md),
      child: Row(
        children: [
          Expanded(
            child: AppText(message, variant: AppTextVariant.bodySmall, color: AppColors.neutral600),
          ),
          TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
        ],
      ),
    );
  }
}
