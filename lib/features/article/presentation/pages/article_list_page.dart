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

/// Semua artikel (dibuka dari "Lihat Semua" di dashboard), urut terbaru.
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
                  child: articles.isEmpty ? const _ArticleListEmpty() : _ArticleListView(articles: articles),
                ),
            };
          },
        ),
      ),
    );
  }
}

class _ArticleListView extends StatelessWidget {
  final List<Article> articles;

  const _ArticleListView({required this.articles});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: AppSpacings.sm),
      itemCount: articles.length,
      itemBuilder: (_, index) => ArticleCard(article: articles[index]),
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
