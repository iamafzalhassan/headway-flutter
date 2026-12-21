import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:headway/core/theme/app_colors.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/domain/entities/news_category.dart';
import 'package:headway/domain/entities/story_cluster.dart';
import 'package:headway/presentation/cubits/news_cubit.dart';
import 'package:headway/presentation/cubits/news_state.dart';
import 'package:headway/presentation/widgets/empty_view.dart';
import 'package:headway/presentation/widgets/hero_story.dart';
import 'package:headway/presentation/widgets/section_label.dart';
import 'package:headway/presentation/widgets/story_row.dart';
import 'package:headway/presentation/widgets/story_skeletons.dart';
import 'package:headway/presentation/widgets/unread_filter_bar.dart';

class CategoryFeed extends StatefulWidget {
  const CategoryFeed({super.key, required this.category, required this.onOpen});

  final NewsCategory category;

  final void Function(List<StoryCluster> clusters, int index) onOpen;

  @override
  State<CategoryFeed> createState() => _CategoryFeedState();
}

class _CategoryFeedState extends State<CategoryFeed> with AutomaticKeepAliveClientMixin {
  static const int _heroWindow = 5;
  static const int _skeletonRows = 6;

  bool _shouldRebuild(NewsState previous, NewsState current) =>
      previous.clusters[widget.category] != current.clusters[widget.category] ||
      previous.isLoading != current.isLoading ||
      previous.isRefreshing != current.isRefreshing ||
      previous.showUnreadOnly != current.showUnreadOnly ||
      previous.keptLinks != current.keptLinks;

  List<Widget> _content(NewsState state, NewsCubit cubit) {
    final clusters = state.clustersFor(widget.category);
    if (state.isLoading || ((state.clusters[widget.category]?.isEmpty ?? true) && state.isRefreshing)) {
      return [
        const SliverToBoxAdapter(child: HeroStorySkeleton()),
        const SliverToBoxAdapter(child: SectionLabel('Latest')),
        SliverList.separated(
          itemBuilder: (_, _) => const StoryRowSkeleton(),
          itemCount: _skeletonRows,
          separatorBuilder: (_, _) => const Divider(endIndent: AppSpacing.lg, indent: AppSpacing.lg),
        ),
      ];
    }
    if (clusters.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: state.showUnreadOnly ? const EmptyView(message: 'Nothing new in this tab since you last read it.', title: 'All caught up') : const EmptyView(message: 'Pull down to check for new stories.', title: 'No stories yet'),
        ),
      ];
    }
    final heroIndex = clusters.take(_heroWindow).toList().indexWhere((cluster) => cluster.lead.imageUrl != null);
    final rows = [
      for (var index = 0; index < clusters.length; index++)
        if (index != heroIndex) clusters[index],
    ];
    final ordered = [if (heroIndex >= 0) clusters[heroIndex], ...rows];
    final rowOffset = ordered.length - rows.length;
    return [
      if (heroIndex >= 0)
        SliverToBoxAdapter(
          child: HeroStory(cluster: clusters[heroIndex], onTap: () => widget.onOpen(ordered, 0)),
        ),
      const SliverToBoxAdapter(child: SectionLabel('Latest')),
      SliverList.separated(
        itemBuilder: (context, index) => StoryRow(cluster: rows[index], onBookmark: () => cubit.setBookmarked(rows[index].lead.link, !rows[index].lead.isBookmarked), onTap: () => widget.onOpen(ordered, rowOffset + index)),
        itemCount: rows.length,
        separatorBuilder: (_, _) => const Divider(endIndent: AppSpacing.lg, indent: AppSpacing.lg),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxxl)),
    ];
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final cubit = context.read<NewsCubit>();
    return BlocBuilder<NewsCubit, NewsState>(
      buildWhen: _shouldRebuild,
      builder: (context, state) => RefreshIndicator(
        color: AppColors.accent,
        onRefresh: cubit.refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: UnreadFilterBar(onMarkAllRead: () => cubit.markCategoryRead(widget.category), onToggle: cubit.toggleUnreadOnly, showUnreadOnly: state.showUnreadOnly, unreadCount: state.unreadCount(widget.category)),
            ),
            ..._content(state, cubit),
          ],
        ),
      ),
    );
  }
}
