import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:headway/core/di/injection_container.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/domain/entities/story.dart';
import 'package:headway/domain/entities/story_cluster.dart';
import 'package:headway/presentation/cubits/bookmarks_cubit.dart';
import 'package:headway/presentation/cubits/bookmarks_state.dart';
import 'package:headway/presentation/cubits/news_cubit.dart';
import 'package:headway/presentation/pages/story_page.dart';
import 'package:headway/presentation/widgets/empty_view.dart';
import 'package:headway/presentation/widgets/snack_bars.dart';
import 'package:headway/presentation/widgets/story_row.dart';
import 'package:headway/presentation/widgets/story_skeletons.dart';

class BookmarksPage extends StatelessWidget {
  const BookmarksPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(create: (_) => serviceLocator<BookmarksCubit>()..load(), child: const _BookmarksView());
}

class _BookmarksView extends StatelessWidget {
  const _BookmarksView();

  static const int _skeletonRows = 6;

  Future<void> _remove(BuildContext context, Story story) async {
    final bookmarks = context.read<BookmarksCubit>();
    await context.read<NewsCubit>().setBookmarked(story.link, false);
    await bookmarks.load();
  }

  Future<void> _open(BuildContext context, List<Story> stories, int index) async {
    final bookmarks = context.read<BookmarksCubit>();
    final news = context.read<NewsCubit>();
    final clusters = [for (final story in stories) StoryCluster(lead: story)];
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoryPage(initialIndex: index, clusters: clusters, onViewed: news.markRead),
      ),
    );
    await bookmarks.load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Bookmarks', maxLines: 1, overflow: TextOverflow.ellipsis)),
    body: BlocConsumer<BookmarksCubit, BookmarksState>(
      listener: (context, state) => context.showMessage(state.errorMessage!),
      listenWhen: (previous, current) => current.errorMessage != null && previous.errorMessage != current.errorMessage,
      builder: (context, state) {
        if (state.isLoading) {
          return ListView.separated(
            itemBuilder: (_, _) => const StoryRowSkeleton(),
            itemCount: _skeletonRows,
            padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder: (_, _) => const Divider(endIndent: AppSpacing.lg, indent: AppSpacing.lg),
          );
        }
        if (state.stories.isEmpty) return const EmptyView(message: 'Tap the bookmark icon on any story to keep it here.', title: 'No bookmarks yet');
        return ListView.separated(
          itemBuilder: (context, index) => StoryRow(
            cluster: StoryCluster(lead: state.stories[index]),
            onBookmark: () => _remove(context, state.stories[index]),
            onTap: () => _open(context, state.stories, index),
          ),
          itemCount: state.stories.length,
          padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
          separatorBuilder: (_, _) => const Divider(endIndent: AppSpacing.lg, indent: AppSpacing.lg),
        );
      },
    ),
  );
}
