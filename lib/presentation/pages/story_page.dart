import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:headway/core/di/injection_container.dart';
import 'package:headway/core/platform/link_share.dart';
import 'package:headway/core/theme/app_colors.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';
import 'package:headway/domain/entities/story_cluster.dart';
import 'package:headway/presentation/cubits/article_cubit.dart';
import 'package:headway/presentation/cubits/news_cubit.dart';
import 'package:headway/presentation/widgets/article_body.dart';
import 'package:headway/presentation/widgets/bookmark_button.dart';
import 'package:headway/presentation/widgets/eyebrow.dart';
import 'package:headway/presentation/widgets/related_source_tile.dart';
import 'package:headway/presentation/widgets/scroll_fade.dart';
import 'package:headway/presentation/widgets/section_label.dart';
import 'package:headway/presentation/widgets/snack_bars.dart';
import 'package:headway/presentation/widgets/story_eyebrow_text.dart';
import 'package:headway/presentation/widgets/story_image.dart';
import 'package:url_launcher/url_launcher.dart';

class StoryPage extends StatefulWidget {
  const StoryPage({super.key, required this.initialIndex, required this.clusters, required this.onViewed});

  final int initialIndex;

  final List<StoryCluster> clusters;

  final ValueChanged<StoryCluster> onViewed;

  @override
  State<StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends State<StoryPage> {
  static const int _articleWindow = 2;

  final Map<String, ArticleCubit> _articles = {};
  final Map<String, bool> _bookmarks = {};

  final Set<String> _viewed = {};

  late final PageController _controller = PageController(initialPage: widget.initialIndex);

  void _markViewed(int index) {
    final cluster = widget.clusters[index];
    if (_viewed.add(cluster.lead.link)) widget.onViewed(cluster);
  }

  void _onPageChanged(int index) {
    _markViewed(index);
    _releaseFarArticles(index);
  }

  void _releaseFarArticles(int index) {
    final nearby = {
      for (var offset = -_articleWindow; offset <= _articleWindow; offset++)
        if (index + offset >= 0 && index + offset < widget.clusters.length) widget.clusters[index + offset].lead.link,
    };
    _articles.removeWhere((link, cubit) {
      final isFar = !nearby.contains(link);
      if (isFar) cubit.close();
      return isFar;
    });
  }

  ArticleCubit _articleFor(StoryCluster cluster) => _articles.putIfAbsent(cluster.lead.link, () => serviceLocator<ArticleCubit>()..load(cluster.lead));

  Future<void> _toggleBookmark(StoryCluster cluster) async {
    final link = cluster.lead.link;
    final isBookmarked = !(_bookmarks[link] ?? cluster.lead.isBookmarked);
    setState(() => _bookmarks[link] = isBookmarked);
    final isSaved = await context.read<NewsCubit>().setBookmarked(link, isBookmarked);
    if (!isSaved && mounted) setState(() => _bookmarks[link] = !isBookmarked);
  }

  @override
  void initState() {
    super.initState();
    _markViewed(widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    for (final cubit in _articles.values) {
      cubit.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageView.builder(
    controller: _controller,
    itemBuilder: (_, index) {
      final cluster = widget.clusters[index];
      return BlocProvider.value(
        key: ValueKey(cluster.lead.link),
        value: _articleFor(cluster),
        child: _StoryView(isBookmarked: _bookmarks[cluster.lead.link] ?? cluster.lead.isBookmarked, cluster: cluster, onToggleBookmark: () => _toggleBookmark(cluster)),
      );
    },
    itemCount: widget.clusters.length,
    onPageChanged: _onPageChanged,
  );
}

class _StoryView extends StatefulWidget {
  const _StoryView({required this.isBookmarked, required this.cluster, required this.onToggleBookmark});

  final bool isBookmarked;

  final StoryCluster cluster;

  final VoidCallback onToggleBookmark;

  @override
  State<_StoryView> createState() => _StoryViewState();
}

class _StoryViewState extends State<_StoryView> {
  bool _hasMoreBelow = false;
  bool _isCollapsed = false;

  bool get _hasImage => widget.cluster.lead.imageUrl != null;

  double get _collapseOffset => _hasImage ? AppSpacing.storyImageHeight - kToolbarHeight : AppSpacing.none;

  Future<void> _share() async {
    final lead = widget.cluster.lead;
    final shared = await LinkShare.share(lead.link, lead.title);
    if (!shared && mounted) context.showMessage('Could not share the story.');
  }

  bool _onScroll(Notification notification) {
    final metrics = switch (notification) {
      ScrollMetricsNotification(:final metrics) => metrics,
      ScrollNotification(:final metrics) => metrics,
      _ => null,
    };
    if (metrics == null) return false;
    final hasMoreBelow = metrics.extentAfter > AppSpacing.none;
    final isCollapsed = metrics.pixels >= _collapseOffset;
    if (hasMoreBelow != _hasMoreBelow || isCollapsed != _isCollapsed) {
      setState(() {
        _hasMoreBelow = hasMoreBelow;
        _isCollapsed = isCollapsed;
      });
    }
    return false;
  }

  Future<void> _open(String link) async {
    final uri = Uri.tryParse(link);
    final opened = uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) context.showMessage('Could not open the link.');
  }

  @override
  Widget build(BuildContext context) {
    final lead = widget.cluster.lead;
    final isOverImage = _hasImage && !_isCollapsed;
    final iconColor = isOverImage ? AppColors.onImage : null;
    return Scaffold(
      body: Stack(
        children: [
          NotificationListener<Notification>(
            onNotification: _onScroll,
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  actions: [
                    IconButton(
                      color: iconColor ?? context.colors.onSurface,
                      icon: const Icon(Icons.share_outlined, size: AppSpacing.iconLg),
                      onPressed: _share,
                      tooltip: 'Share link',
                    ),
                    BookmarkButton(color: iconColor ?? context.colors.onSurface, isBookmarked: widget.isBookmarked, onPressed: widget.onToggleBookmark, size: AppSpacing.iconLg),
                  ],
                  expandedHeight: _hasImage ? AppSpacing.storyImageHeight : null,
                  flexibleSpace: _hasImage
                      ? FlexibleSpaceBar(
                          background: Stack(
                            fit: StackFit.expand,
                            children: [
                              StoryImage(url: lead.imageUrl),
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(begin: Alignment.topCenter, colors: [AppColors.imageTopScrim, AppColors.transparent], end: Alignment.bottomCenter, stops: [0, 0.5]),
                                ),
                              ),
                            ],
                          ),
                        )
                      : null,
                  foregroundColor: iconColor,
                  pinned: true,
                  systemOverlayStyle: isOverImage ? SystemUiOverlayStyle.light : null,
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Eyebrow(widget.cluster.eyebrowText(DateTime.now())),
                        const SizedBox(height: AppSpacing.md),
                        Text(lead.title, style: context.text.headlineMedium),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.none, AppSpacing.lg, AppSpacing.lg),
                  sliver: ArticleBody(story: lead),
                ),
                if (widget.cluster.related.isNotEmpty) ...[
                  const SliverToBoxAdapter(child: SectionLabel('Also covered by')),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    sliver: SliverList.list(
                      children: [for (final (index, story) in widget.cluster.related.indexed) RelatedSourceTile(number: index + 1, onTap: () => _open(story.link), story: story)],
                    ),
                  ),
                ],
                SliverToBoxAdapter(child: SizedBox(height: AppSpacing.controlHeight + AppSpacing.lg + MediaQuery.paddingOf(context).bottom)),
              ],
            ),
          ),
          Positioned(
            bottom: AppSpacing.none,
            left: AppSpacing.none,
            right: AppSpacing.none,
            child: _OpenOriginalBar(isFaded: _hasMoreBelow, onPressed: () => _open(lead.link), sourceName: lead.sourceName),
          ),
        ],
      ),
    );
  }
}

class _OpenOriginalBar extends StatelessWidget {
  const _OpenOriginalBar({required this.isFaded, required this.sourceName, required this.onPressed});

  final bool isFaded;

  final String sourceName;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScrollFade(isVisible: isFaded),
        ColoredBox(
          color: background,
          child: SafeArea(
            minimum: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.none, AppSpacing.lg, AppSpacing.lg),
            top: false,
            child: ElevatedButton(
              onPressed: onPressed,
              child: Text('Open original on $sourceName', maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
        ),
      ],
    );
  }
}
