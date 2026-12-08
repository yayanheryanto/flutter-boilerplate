import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:emas/core/constants/app_spacings.dart';
import 'package:emas/core/di/injection.dart';
import 'package:emas/features/article/domain/entities/article.dart';
import 'package:emas/features/article/presentation/bloc/article_list/article_list_cubit.dart';
import 'package:emas/features/article/presentation/widgets/article_section.dart';
import 'package:emas/shared/layouts/app_scaffold_wrapper.dart';
import 'package:emas/shared/theme/app_colors.dart';
import 'package:emas/shared/widgets/appbar/app_page_bar.dart';
import 'package:emas/shared/widgets/design_system.dart';

/// Semua artikel (dibuka dari "Lihat Semua" di dashboard), urut terbaru,
/// 10 per halaman; halaman berikutnya dimuat saat scroll mendekati bawah.
class ArticleListPage extends StatelessWidget {
  const ArticleListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<ArticleListCubit>();
        unawaited(cubit.load());
        return cubit;
      },
      child: AppScaffoldWrapper(
        backgroundColor: AppColors.white,
        appBar: const AppPageBar(title: 'Artikel'),
        body: BlocBuilder<ArticleListCubit, ArticleListState>(
          builder: (context, state) {
            return switch (state) {
              ArticleListLoading() => const _ArticleListSkeleton(),
              ArticleListFailure(:final message) => ErrorStateWidget(
                  message: message,
                  onRetry: () => unawaited(context.read<ArticleListCubit>().load()),
                ),
              ArticleListLoaded(:final articles) => RefreshIndicator(
                  onRefresh: () => context.read<ArticleListCubit>().load(),
                  child: articles.isEmpty ? const _ArticleListEmpty() : _ArticleListView(state: state),
                ),
            };
          },
        ),
      ),
    );
  }
}

class _ArticleListView extends StatelessWidget {
  final ArticleListLoaded state;

  const _ArticleListView({required this.state});

  /// Mulai memuat halaman berikutnya bila sisa scroll di bawah < ini.
  static const double _loadMoreThreshold = 400;

  @override
  Widget build(BuildContext context) {
    final List<Article> articles = state.articles;
    final showFooter = state.hasMore || state.loadMoreFailed;
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < _loadMoreThreshold && !state.loadMoreFailed) {
          unawaited(context.read<ArticleListCubit>().loadMore());
        }
        return false;
      },
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: AppSpacings.sm),
        itemCount: articles.length + (showFooter ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < articles.length) return ArticleCard(article: articles[index]);
          // Footer: gagal → Coba lagi; selain itu skeleton halaman berikutnya.
          if (state.loadMoreFailed) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacings.md),
              child: Column(
                children: [
                  const AppText('Gagal memuat artikel berikutnya', color: AppColors.textSecondary),
                  TextButton(
                    onPressed: () => unawaited(context.read<ArticleListCubit>().loadMore()),
                    child: const AppText('Coba lagi', color: AppColors.info500),
                  ),
                ],
              ),
            );
          }
          return const ArticleCardSkeleton();
        },
      ),
    );
  }
}

class _ArticleListSkeleton extends StatelessWidget {
  const _ArticleListSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: AppSpacings.sm),
      itemCount: 6,
      itemBuilder: (_, _) => const ArticleCardSkeleton(),
    );
  }
}

/// Tetap bisa ditarik untuk refresh walau kosong.
class _ArticleListEmpty extends StatelessWidget {
  const _ArticleListEmpty();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: constraints.maxHeight,
          child: const EmptyStateWidget(
            icon: Icons.article_outlined,
            title: 'Belum ada artikel',
          ),
        ),
      ),
    );
  }
}
