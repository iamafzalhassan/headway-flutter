import 'dart:isolate';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:headway/core/error/cache_exception.dart';
import 'package:headway/core/error/failure.dart';
import 'package:headway/core/error/server_exception.dart';
import 'package:headway/core/utils/charset.dart';
import 'package:headway/core/utils/html_text.dart';
import 'package:headway/data/datasources/feed_remote_data_source.dart';
import 'package:headway/data/datasources/news_local_data_source.dart';
import 'package:headway/data/datasources/settings_local_data_source.dart';
import 'package:headway/domain/entities/article_block.dart';
import 'package:headway/domain/entities/feed_catalog.dart';
import 'package:headway/domain/entities/feed_source.dart';
import 'package:headway/domain/entities/news_category.dart';
import 'package:headway/domain/entities/story.dart';
import 'package:headway/domain/entities/story_cluster.dart';
import 'package:headway/domain/repositories/news_repository.dart';
import 'package:headway/domain/services/article_extractor.dart';
import 'package:headway/domain/services/feed_parser.dart';
import 'package:headway/domain/services/story_filter.dart';
import 'package:headway/domain/services/story_merger.dart';

class NewsRepositoryImpl implements NewsRepository {
  static const Failure _unexpected = Failure('Something went wrong. Try again.');

  final FeedRemoteDataSource _remote;

  final NewsLocalDataSource _news;

  final SettingsLocalDataSource _settings;

  bool _isFillingDetails = false;

  NewsRepositoryImpl(this._remote, this._news, this._settings);

  Future<bool> _isStale(DateTime now) async {
    final lastRefreshAt = await _settings.lastRefreshAt();
    return lastRefreshAt == null || now.difference(lastRefreshAt) >= FeedCatalog.refreshInterval;
  }

  Future<DateTime> _cutoff(DateTime now) async {
    final retained = now.subtract(Duration(days: await _settings.retentionDays()));
    final installedAt = (await _settings.installedAt()).toLocal();
    final installDay = DateTime(installedAt.year, installedAt.month, installedAt.day);
    return installDay.isAfter(retained) ? installDay : retained;
  }

  Future<({Uint8List bytes, String? contentType})?> _fetchBody(FeedSource source) async {
    try {
      return await _remote.fetchFeed(source.url);
    } on ServerException {
      return null;
    }
  }

  static bool _isAggregated(Story story) => Uri.tryParse(story.link)?.host == FeedCatalog.googleNewsHost;

  static Future<Map<NewsCategory, List<StoryCluster>>> _clusterInBackground(Map<NewsCategory, List<Story>> stories, List<String> muteWords) => Isolate.run(() => _clusterAll(stories, muteWords));

  static Map<NewsCategory, List<StoryCluster>> _clusterAll(Map<NewsCategory, List<Story>> stories, List<String> muteWords) {
    final filter = StoryFilter(muteWords);
    return {for (final entry in stories.entries) entry.key: StoryMerger.merge(entry.value.where((story) => !filter.isMuted(story)).toList())};
  }

  static Future<List<ArticleBlock>> _extractInBackground(Uint8List page) => Isolate.run(() => ArticleExtractor.extract(Charset.decode(page)));

  static Future<List<Story>> _detailsInBackground(List<({String head, Story story})> pages) => Isolate.run(() => [for (final page in pages) ?_withPageDetails(page.story, page.head)]);

  static Story? _withPageDetails(Story story, String head) {
    final description = HtmlText.metaDescription(head);
    final image = story.imageUrl == null ? HtmlText.metaImage(head, story.link) : null;
    final hasLongerSummary = description != null && description.length > story.summary.length;
    return hasLongerSummary || image != null ? story.copyWith(imageUrl: image, summary: hasLongerSummary ? description : null) : null;
  }

  static Future<List<Story>> _parseInBackground(List<({Uint8List bytes, String? contentType, FeedSource source})> fetched, DateTime now, DateTime cutoff) => Isolate.run(() {
    final stories = <String, Story>{};
    for (final item in fetched) {
      for (final story in _parseSafely(Charset.decode(item.bytes, contentType: item.contentType), item.source, now, cutoff)) {
        stories.putIfAbsent(story.link, () => story);
      }
    }
    return stories.values.toList();
  });

  static List<Story> _parseSafely(String body, FeedSource source, DateTime now, DateTime cutoff) {
    try {
      return [
        for (final story in FeedParser.parse(body, source, now))
          if (story.publishedAt.isAfter(cutoff)) story.publishedAt.isAfter(now) ? story.copyWith(publishedAt: now) : story,
      ];
    } on FormatException {
      return const [];
    }
  }

  Future<int> _fillPageDetails() async {
    final queue = await _news.needingDetails(await _cutoff(DateTime.now().toUtc()), FeedCatalog.minSummaryLength, FeedCatalog.maxPageFetches);
    if (queue.isEmpty) return 0;
    await _news.markDetailsChecked([for (final story in queue) story.link]);
    final targets = queue.where((story) => !_isAggregated(story)).toList();
    final pages = <({String head, Story story})>[];
    var next = 0;
    Future<void> worker() async {
      while (next < targets.length) {
        final story = targets[next++];
        final head = await _remote.fetchPageHead(story.link);
        if (head != null) pages.add((head: head, story: story));
      }
    }

    await Future.wait([for (var index = 0; index < FeedCatalog.pageFetchConcurrency; index++) worker()]);
    final updated = await _detailsInBackground(pages);
    await _news.saveDetails(updated);
    return updated.length;
  }

  @override
  Future<Either<Failure, List<ArticleBlock>>> article(Story story) async {
    try {
      final now = DateTime.now().toUtc();
      final saved = await _news.article(story.link);
      final blocks = saved.blocks;
      final failedAt = saved.failedAt;
      if (blocks != null && (blocks.isNotEmpty || (failedAt != null && now.difference(failedAt) < FeedCatalog.articleRetryInterval))) return Right(blocks);
      if (_isAggregated(story)) return const Right([]);
      final extracted = await _extractInBackground(await _remote.fetchPage(story.link));
      await _news.saveArticle(story.link, extracted, extracted.isEmpty ? now : null);
      return Right(extracted);
    } on ServerException {
      return const Left(Failure('Could not load the full article. Check your connection.'));
    } on CacheException catch (error) {
      return Left(Failure(error.message));
    } catch (_) {
      return const Left(_unexpected);
    }
  }

  @override
  Future<Either<Failure, List<Story>>> bookmarked() async {
    try {
      return Right(await _news.bookmarked());
    } on CacheException catch (error) {
      return Left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, Map<NewsCategory, List<StoryCluster>>>> clusters() async {
    try {
      final cutoff = await _cutoff(DateTime.now().toUtc());
      final muteWords = await _settings.muteWords();
      final stories = {for (final category in NewsCategory.values) category: await _news.storiesFor(category, cutoff)};
      return Right(await _clusterInBackground(stories, muteWords));
    } on CacheException catch (error) {
      return Left(Failure(error.message));
    } catch (_) {
      return const Left(_unexpected);
    }
  }

  @override
  Future<Either<Failure, int>> fillPageDetails() async {
    if (_isFillingDetails) return const Right(0);
    _isFillingDetails = true;
    try {
      return Right(await _fillPageDetails());
    } on CacheException catch (error) {
      return Left(Failure(error.message));
    } catch (_) {
      return const Left(_unexpected);
    } finally {
      _isFillingDetails = false;
    }
  }

  @override
  Future<Either<Failure, bool>> isStale() async {
    try {
      return Right(await _isStale(DateTime.now().toUtc()));
    } on CacheException catch (error) {
      return Left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> markRead(List<String> links) async {
    try {
      await _news.markRead(links);
      return const Right(unit);
    } on CacheException catch (error) {
      return Left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, int>> refresh({bool force = false}) async {
    try {
      final now = DateTime.now().toUtc();
      if (!force && !await _isStale(now)) return const Right(0);
      final cutoff = await _cutoff(now);
      final sources = (await _settings.sources()).where((source) => source.enabled).toList();
      final bodies = await Future.wait(sources.map(_fetchBody));
      final fetched = [
        for (final (index, body) in bodies.indexed)
          if (body != null) (bytes: body.bytes, contentType: body.contentType, source: sources[index]),
      ];
      if (sources.isNotEmpty && fetched.isEmpty) return const Left(Failure('Could not refresh. Check your connection.'));
      final stories = await _parseInBackground(fetched, now, cutoff);
      final known = await _news.allLinks();
      final fresh = stories.where((story) => !known.contains(story.link)).length;
      await _news.saveStories(stories);
      await _news.prune(cutoff);
      await _settings.setLastRefreshAt(now);
      return Right(fresh);
    } on CacheException catch (error) {
      return Left(Failure(error.message));
    } catch (_) {
      return const Left(_unexpected);
    }
  }

  @override
  Future<Either<Failure, Unit>> setBookmarked(String link, bool isBookmarked) async {
    try {
      await _news.setBookmarked(link, isBookmarked);
      return const Right(unit);
    } on CacheException catch (error) {
      return Left(Failure(error.message));
    }
  }
}
