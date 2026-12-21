import 'package:headway/data/datasources/database_schema.dart';

abstract final class MuteWordsQueries {
  static const String all = 'SELECT ${DatabaseSchema.columnWord} FROM ${DatabaseSchema.tableMuteWords} ORDER BY ${DatabaseSchema.columnWord}';
  static const String delete = 'DELETE FROM ${DatabaseSchema.tableMuteWords} WHERE ${DatabaseSchema.columnWord} = ?';
  static const String insertIgnore = 'INSERT OR IGNORE INTO ${DatabaseSchema.tableMuteWords} (${DatabaseSchema.columnWord}) VALUES (?)';
}
