import 'package:headway/core/error/cache_exception.dart';
import 'package:headway/data/datasources/database_schema.dart';
import 'package:headway/data/datasources/source_rows.dart';
import 'package:headway/data/queries/mute_words_queries.dart';
import 'package:headway/data/queries/settings_queries.dart';
import 'package:headway/data/queries/sources_queries.dart';
import 'package:headway/domain/entities/feed_catalog.dart';
import 'package:headway/domain/entities/feed_source.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class SettingsLocalDataSource {
  Future<void> addMuteWord(String word);

  Future<void> addSource(FeedSource source);

  Future<DateTime> installedAt();

  Future<DateTime?> lastRefreshAt();

  Future<List<String>> muteWords();

  Future<void> removeMuteWord(String word);

  Future<void> removeSource(int id);

  Future<int> retentionDays();

  Future<void> setLastRefreshAt(DateTime time);

  Future<void> setRetentionDays(int days);

  Future<void> setSourceEnabled(int id, bool enabled);

  Future<List<FeedSource>> sources();
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  final Database _database;

  SettingsLocalDataSourceImpl(this._database);

  Future<T> _guard<T>(Future<T> Function() action, String message) async {
    try {
      return await action();
    } on DatabaseException {
      throw CacheException(message);
    } on ArgumentError {
      throw CacheException(message);
    }
  }

  Future<String?> _read(String key) async {
    final rows = await _database.rawQuery(SettingsQueries.read, [key]);
    return rows.isEmpty ? null : rows.first[DatabaseSchema.columnValue] as String?;
  }

  @override
  Future<void> addMuteWord(String word) => _guard(() => _database.rawInsert(MuteWordsQueries.insertIgnore, [word]), 'Could not save the mute word.');

  @override
  Future<void> addSource(FeedSource source) => _guard(() => _database.rawInsert(SourcesQueries.insert, SourceRows.insertArgs(source)), 'That feed is already in your sources.');

  @override
  Future<DateTime> installedAt() => _guard(() async {
    final value = int.tryParse(await _read(DatabaseSchema.keyInstalledAt) ?? '');
    if (value != null) return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
    final now = DateTime.now().toUtc();
    await _database.rawInsert(SettingsQueries.write, [DatabaseSchema.keyInstalledAt, '${now.millisecondsSinceEpoch}']);
    return now;
  }, 'Could not read settings.');

  @override
  Future<DateTime?> lastRefreshAt() => _guard(() async {
    final value = int.tryParse(await _read(DatabaseSchema.keyLastRefreshAt) ?? '');
    return value == null ? null : DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
  }, 'Could not read settings.');

  @override
  Future<List<String>> muteWords() => _guard(() async => (await _database.rawQuery(MuteWordsQueries.all)).map((row) => row[DatabaseSchema.columnWord]! as String).toList(), 'Could not read mute words.');

  @override
  Future<void> removeMuteWord(String word) => _guard(() => _database.rawDelete(MuteWordsQueries.delete, [word]), 'Could not remove the mute word.');

  @override
  Future<void> removeSource(int id) => _guard(() async {
    final batch = _database.batch()
      ..rawDelete(SourcesQueries.deleteStories, [id])
      ..rawDelete(SourcesQueries.delete, [id]);
    await batch.commit(noResult: true);
  }, 'Could not remove the source.');

  @override
  Future<int> retentionDays() => _guard(() async => int.tryParse(await _read(DatabaseSchema.keyRetentionDays) ?? '') ?? FeedCatalog.defaultRetentionDays, 'Could not read settings.');

  @override
  Future<void> setLastRefreshAt(DateTime time) => _guard(() => _database.rawInsert(SettingsQueries.write, [DatabaseSchema.keyLastRefreshAt, '${time.millisecondsSinceEpoch}']), 'Could not save settings.');

  @override
  Future<void> setRetentionDays(int days) => _guard(() => _database.rawInsert(SettingsQueries.write, [DatabaseSchema.keyRetentionDays, '$days']), 'Could not save settings.');

  @override
  Future<void> setSourceEnabled(int id, bool enabled) => _guard(() => _database.rawUpdate(SourcesQueries.setEnabled, [enabled ? 1 : 0, id]), 'Could not update the source.');

  @override
  Future<List<FeedSource>> sources() => _guard(() async => (await _database.rawQuery(SourcesQueries.all)).map(SourceRows.toSource).toList(), 'Could not read sources.');
}
