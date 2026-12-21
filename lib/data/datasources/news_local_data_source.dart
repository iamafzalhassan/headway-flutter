import 'package:headway/core/error/cache_exception.dart';
import 'package:headway/data/datasources/article_rows.dart';
import 'package:headway/data/datasources/database_schema.dart';
import 'package:headway/data/datasources/story_rows.dart';
import 'package:headway/data/queries/stories_queries.dart';
import 'package:headway/domain/entities/article_block.dart';
import 'package:headway/domain/entities/news_category.dart';
import 'package:headway/domain/entities/story.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class NewsLocalDataSource {
  Future<Set<String>> allLinks();

  Future<({List<ArticleBlock>? blocks, DateTime? failedAt})> article(String link);

  Future<List<Story>> bookmarked();

  Future<void> markDetailsChecked(List<String> links);

  Future<void> markRead(List<String> links);

  Future<List<Story>> needingDetails(DateTime cutoff, int minSummaryLength, int limit);

  Future<void> prune(DateTime cutoff);

  Future<void> saveArticle(String link, List<ArticleBlock> blocks, DateTime? failedAt);

  Future<void> saveDetails(List<Story> stories);

  Future<void> saveStories(List<Story> stories);

  Future<void> setBookmarked(String link, bool isBookmarked);

  Future<List<Story>> storiesFor(NewsCategory category, DateTime cutoff);
}

class NewsLocalDataSourceImpl implements NewsLocalDataSource {
  final Database _database;

  NewsLocalDataSourceImpl(this._database);

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DatabaseException {
      throw const CacheException('Could not read saved stories.');
    } on ArgumentError {
      throw const CacheException('Could not read saved stories.');
    }
  }

  Future<void> _updateEach(String query, List<List<Object?>> arguments) async {
    final batch = _database.batch();
    for (final values in arguments) {
      batch.rawUpdate(query, values);
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<Set<String>> allLinks() => _guard(() async => (await _database.rawQuery(StoriesQueries.allLinks)).map((row) => row[DatabaseSchema.columnLink]! as String).toSet());

  @override
  Future<({List<ArticleBlock>? blocks, DateTime? failedAt})> article(String link) => _guard(() async {
    final rows = await _database.rawQuery(StoriesQueries.article, [link]);
    final stored = rows.isEmpty ? null : rows.first[DatabaseSchema.columnArticle] as String?;
    final failedAt = rows.isEmpty ? null : rows.first[DatabaseSchema.columnArticleFailedAt] as int?;
    return (blocks: stored == null ? null : ArticleRows.decode(stored), failedAt: failedAt == null ? null : DateTime.fromMillisecondsSinceEpoch(failedAt, isUtc: true));
  });

  @override
  Future<List<Story>> bookmarked() => _guard(() async => (await _database.rawQuery(StoriesQueries.bookmarked)).map(StoryRows.toStory).toList());

  @override
  Future<void> markDetailsChecked(List<String> links) => _guard(
    () => _updateEach(StoriesQueries.markDetailsChecked, [
      for (final link in links) [link],
    ]),
  );

  @override
  Future<void> markRead(List<String> links) => _guard(
    () => _updateEach(StoriesQueries.markRead, [
      for (final link in links) [link],
    ]),
  );

  @override
  Future<List<Story>> needingDetails(DateTime cutoff, int minSummaryLength, int limit) =>
      _guard(() async => (await _database.rawQuery(StoriesQueries.needingDetails, [minSummaryLength, cutoff.millisecondsSinceEpoch, limit])).map(StoryRows.toStory).toList());

  @override
  Future<void> prune(DateTime cutoff) => _guard(() => _database.rawDelete(StoriesQueries.prune, [cutoff.millisecondsSinceEpoch]));

  @override
  Future<void> saveArticle(String link, List<ArticleBlock> blocks, DateTime? failedAt) => _guard(() => _database.rawUpdate(StoriesQueries.setArticle, [ArticleRows.encode(blocks), failedAt?.millisecondsSinceEpoch, link]));

  @override
  Future<void> saveDetails(List<Story> stories) => _guard(() => _updateEach(StoriesQueries.updateDetails, [for (final story in stories) StoryRows.detailsArgs(story)]));

  @override
  Future<void> saveStories(List<Story> stories) => _guard(() async {
    final batch = _database.batch();
    for (final story in stories) {
      batch
        ..rawInsert(StoriesQueries.insertIgnore, StoryRows.insertArgs(story))
        ..rawUpdate(StoriesQueries.update, StoryRows.updateArgs(story));
    }
    await batch.commit(noResult: true);
  });

  @override
  Future<void> setBookmarked(String link, bool isBookmarked) => _guard(() => _database.rawUpdate(StoriesQueries.setBookmarked, [isBookmarked ? 1 : 0, link]));

  @override
  Future<List<Story>> storiesFor(NewsCategory category, DateTime cutoff) => _guard(() async => (await _database.rawQuery(StoriesQueries.byCategory, [category.name, cutoff.millisecondsSinceEpoch])).map(StoryRows.toStory).toList());
}
