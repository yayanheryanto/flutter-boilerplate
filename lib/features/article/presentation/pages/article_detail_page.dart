import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';

import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/article/domain/entities/article.dart';
import 'package:emas/features/article/presentation/bloc/article_detail/article_detail_cubit.dart';
import 'package:emas/features/article/presentation/widgets/article_meta.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Detail artikel: gambar, kategori, judul, penulis, tanggal, dan isi.
class ArticleDetailPage extends StatelessWidget {
  final String articleId;

  const ArticleDetailPage({super.key, required this.articleId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<ArticleDetailCubit>();
        unawaited(cubit.load(articleId));
        return cubit;
      },
      child: AppScaffoldWrapper(
        backgroundColor: AppColors.white,
        appBar: const AppPageBar(title: 'Artikel'),
        body: BlocBuilder<ArticleDetailCubit, ArticleDetailState>(
          builder: (context, state) {
            return switch (state) {
              ArticleDetailLoading() => const _ArticleDetailSkeleton(),
              ArticleDetailFailure(:final message) => ErrorStateWidget(
                  message: message,
                  onRetry: () => unawaited(context.read<ArticleDetailCubit>().load(articleId)),
                ),
              ArticleDetailLoaded(:final article) => _ArticleDetailContent(article: article),
            };
          },
        ),
      ),
    );
  }
}

class _ArticleDetailContent extends StatelessWidget {
  final Article article;

  const _ArticleDetailContent({required this.article});

  @override
  Widget build(BuildContext context) {
    final paragraphs = article.content.split(RegExp(r'\n\s*\n')).where((p) => p.trim().isNotEmpty);
    final meta = articleMetaLabel(article);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacings.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tag Hero sama dengan kartu di dashboard → transisi gambar mulus.
          Hero(
            tag: 'article-image-${article.id}',
            child: Container(
              width: double.infinity,
              color: Colors.grey.shade200,
              child: AppImage(src: article.imageUrl, width: double.infinity, height: 28.h),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacings.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (article.category.isNotEmpty) ...[
                  AppText(
                    article.category.toUpperCase(),
                    variant: AppTextVariant.labelMedium,
                    fontWeight: FontWeight.w700,
                    color: AppColors.info500,
                  ),
                  const AppSpacer.xs(),
                ],
                AppText(
                  article.title,
                  variant: AppTextVariant.headlineSmall,
                  fontWeight: FontWeight.w700,
                ),
                const AppSpacer.sm(),
                AppText(
                  [if (article.author.isNotEmpty) article.author, if (meta.isNotEmpty) meta].join(' · '),
                  variant: AppTextVariant.bodySmall,
                  color: AppColors.neutral500,
                ),
                const AppSpacer.md(),
                const Divider(height: 1, color: AppColors.neutral200),
                const AppSpacer.md(),
                for (final paragraph in paragraphs) ...[
                  AppText(paragraph.trim(), color: AppColors.neutral700, height: 1.5),
                  const AppSpacer.md(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleDetailSkeleton extends StatelessWidget {
  const _ArticleDetailSkeleton();

  /// Lebar baris tiap paragraf; meniru panjang paragraf yang bervariasi.
  static const List<List<double>> _paragraphs = [
    [1, 1, 1, 0.6],
    [1, 1, 0.85],
    [1, 1, 1, 1, 0.4],
    [1, 0.7],
  ];

  @override
  Widget build(BuildContext context) {
    // Urutan & jarak sama dengan _ArticleDetailContent.
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: double.infinity, height: 28.h, borderRadius: 0),
          Padding(
            padding: const EdgeInsets.all(AppSpacings.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kategori (labelMedium).
                const SkeletonLines(widthFactors: [0.22], fontSize: 12),
                const AppSpacer.xs(),
                // Judul (headlineSmall, 2–3 baris).
                const SkeletonLines(widthFactors: [1, 0.9, 0.45], fontSize: 24),
                const AppSpacer.sm(),
                // Penulis · tanggal · waktu baca (bodySmall).
                const SkeletonLines(widthFactors: [0.6], fontSize: 12),
                const AppSpacer.md(),
                const Divider(height: 1, color: AppColors.neutral200),
                const AppSpacer.md(),
                for (final lines in _paragraphs) ...[
                  SkeletonLines(widthFactors: lines, lineHeight: 1.5),
                  const AppSpacer.md(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
