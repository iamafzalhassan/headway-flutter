import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/domain/entities/news_category.dart';
import 'package:headway/domain/entities/story_cluster.dart';
import 'package:headway/presentation/cubits/news_cubit.dart';
import 'package:headway/presentation/cubits/news_state.dart';
import 'package:headway/presentation/pages/bookmarks_page.dart';
import 'package:headway/presentation/pages/settings_page.dart';
import 'package:headway/presentation/pages/story_page.dart';
import 'package:headway/presentation/widgets/category_feed.dart';
import 'package:headway/presentation/widgets/category_tab_bar.dart';
import 'package:headway/presentation/widgets/snack_bars.dart';
import 'package:headway/presentation/widgets/wordmark.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final AppLifecycleListener _lifecycle;

  Future<void> _openBookmarks() async {
    final news = context.read<NewsCubit>();
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BookmarksPage()));
    await news.reload();
  }

  Future<void> _openSettings() async {
    final news = context.read<NewsCubit>();
    final sourcesChanged = await Navigator.of(context).push(MaterialPageRoute<bool>(builder: (_) => const SettingsPage()));
    await (sourcesChanged == true ? news.refresh() : news.reload());
  }

  Future<void> _openStory(List<StoryCluster> clusters, int index) async {
    final news = context.read<NewsCubit>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoryPage(initialIndex: index, clusters: clusters, onViewed: news.markRead),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: context.read<NewsCubit>().refreshIfStale);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: NewsCategory.values.length,
    child: BlocListener<NewsCubit, NewsState>(
      listener: (context, state) => context.showMessage(state.errorMessage!),
      listenWhen: (previous, current) => current.errorMessage != null && previous.errorMessage != current.errorMessage,
      child: Scaffold(
        appBar: AppBar(
          actions: [
            IconButton(
              icon: const Icon(Icons.bookmarks_outlined, size: AppSpacing.iconLg),
              onPressed: _openBookmarks,
              tooltip: 'Bookmarks',
            ),
            IconButton(
              icon: const Icon(Icons.tune_rounded, size: AppSpacing.iconLg),
              onPressed: _openSettings,
              tooltip: 'Settings',
            ),
          ],
          bottom: const CategoryTabBar(),
          centerTitle: false,
          title: const Wordmark(),
        ),
        body: TabBarView(
          children: [for (final category in NewsCategory.values) CategoryFeed(category: category, onOpen: _openStory)],
        ),
      ),
    ),
  );
}
