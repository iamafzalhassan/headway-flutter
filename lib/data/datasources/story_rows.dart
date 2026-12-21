import 'package:headway/data/datasources/database_schema.dart';
import 'package:headway/domain/entities/news_category.dart';
import 'package:headway/domain/entities/story.dart';

abstract final class StoryRows {
  static List<Object?> detailsArgs(Story story) => [story.summary, story.summary, story.imageUrl, story.link];

  static List<Object?> insertArgs(Story story) => [story.link, story.title, story.summary, story.imageUrl, story.sourceName, story.category.name, story.publishedAt.millisecondsSinceEpoch];

  static Story toStory(Map<String, Object?> row) => Story(
    isBookmarked: row[DatabaseSchema.columnIsBookmarked] == 1,
    isRead: row[DatabaseSchema.columnIsRead] == 1,
    link: row[DatabaseSchema.columnLink]! as String,
    sourceName: row[DatabaseSchema.columnSourceName]! as String,
    summary: row[DatabaseSchema.columnSummary]! as String,
    title: row[DatabaseSchema.columnTitle]! as String,
    imageUrl: row[DatabaseSchema.columnImageUrl] as String?,
    publishedAt: DateTime.fromMillisecondsSinceEpoch(row[DatabaseSchema.columnPublishedAt]! as int, isUtc: true),
    category: NewsCategory.values.byName(row[DatabaseSchema.columnCategory]! as String),
  );

  static List<Object?> updateArgs(Story story) => [story.title, story.summary, story.summary, story.imageUrl, story.publishedAt.millisecondsSinceEpoch, story.link];
}
