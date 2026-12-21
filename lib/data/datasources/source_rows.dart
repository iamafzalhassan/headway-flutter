import 'package:headway/data/datasources/database_schema.dart';
import 'package:headway/domain/entities/feed_source.dart';
import 'package:headway/domain/entities/news_category.dart';

abstract final class SourceRows {
  static List<Object?> insertArgs(FeedSource source) => [source.name, source.url, source.category.name, source.enabled ? 1 : 0, source.isDefault ? 1 : 0];

  static FeedSource toSource(Map<String, Object?> row) => FeedSource(
    enabled: row[DatabaseSchema.columnEnabled] == 1,
    isDefault: row[DatabaseSchema.columnIsDefault] == 1,
    id: row[DatabaseSchema.columnId] as int?,
    name: row[DatabaseSchema.columnName]! as String,
    url: row[DatabaseSchema.columnUrl]! as String,
    category: NewsCategory.values.byName(row[DatabaseSchema.columnCategory]! as String),
  );
}
