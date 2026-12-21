import 'package:headway/data/datasources/database_schema.dart';
import 'package:headway/data/datasources/source_rows.dart';
import 'package:headway/data/queries/mute_words_queries.dart';
import 'package:headway/data/queries/schema_queries.dart';
import 'package:headway/data/queries/sources_queries.dart';
import 'package:headway/domain/entities/feed_catalog.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

abstract final class AppDatabase {
  static Future<Database> open() async => openDatabase(join(await getDatabasesPath(), DatabaseSchema.databaseName), onCreate: _create, onUpgrade: _upgrade, version: DatabaseSchema.version);

  static Future<void> _create(Database database, int version) async {
    final batch = database.batch();
    for (final statement in SchemaQueries.create) {
      batch.execute(statement);
    }
    for (final source in FeedCatalog.defaultSources) {
      batch.rawInsert(SourcesQueries.insert, SourceRows.insertArgs(source));
    }
    for (final word in FeedCatalog.defaultMuteWords) {
      batch.rawInsert(MuteWordsQueries.insertIgnore, [word]);
    }
    await batch.commit(noResult: true);
  }

  static Future<void> _upgrade(Database database, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      for (final statement in SchemaQueries.upgradeToVersion2) {
        await database.execute(statement);
      }
    }
    if (oldVersion < 3) {
      final batch = database.batch();
      for (final source in FeedCatalog.defaultSources) {
        batch.rawInsert(SourcesQueries.insertIgnore, SourceRows.insertArgs(source));
      }
      for (final word in FeedCatalog.muteWordsAddedInVersion3) {
        batch.rawInsert(MuteWordsQueries.insertIgnore, [word]);
      }
      await batch.commit(noResult: true);
    }
    if (oldVersion < 4) {
      for (final statement in SchemaQueries.upgradeToVersion4) {
        await database.execute(statement);
      }
    }
  }
}
