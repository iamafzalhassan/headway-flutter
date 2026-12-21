import 'package:headway/data/datasources/database_schema.dart';

abstract final class SourcesQueries {
  static const String all = 'SELECT * FROM ${DatabaseSchema.tableSources} ORDER BY ${DatabaseSchema.columnIsDefault} DESC, ${DatabaseSchema.columnId}';
  static const String delete = 'DELETE FROM ${DatabaseSchema.tableSources} WHERE ${DatabaseSchema.columnId} = ? AND ${DatabaseSchema.columnIsDefault} = 0';
  static const String deleteStories = 'DELETE FROM ${DatabaseSchema.tableStories} WHERE ${DatabaseSchema.columnSourceName} = (SELECT ${DatabaseSchema.columnName} FROM ${DatabaseSchema.tableSources} WHERE ${DatabaseSchema.columnId} = ? AND ${DatabaseSchema.columnIsDefault} = 0) AND ${DatabaseSchema.columnIsBookmarked} = 0';
  static const String insert = 'INSERT INTO ${DatabaseSchema.tableSources} (${DatabaseSchema.columnName}, ${DatabaseSchema.columnUrl}, ${DatabaseSchema.columnCategory}, ${DatabaseSchema.columnEnabled}, ${DatabaseSchema.columnIsDefault}) VALUES (?, ?, ?, ?, ?)';
  static const String insertIgnore = 'INSERT OR IGNORE INTO ${DatabaseSchema.tableSources} (${DatabaseSchema.columnName}, ${DatabaseSchema.columnUrl}, ${DatabaseSchema.columnCategory}, ${DatabaseSchema.columnEnabled}, ${DatabaseSchema.columnIsDefault}) VALUES (?, ?, ?, ?, ?)';
  static const String setEnabled = 'UPDATE ${DatabaseSchema.tableSources} SET ${DatabaseSchema.columnEnabled} = ? WHERE ${DatabaseSchema.columnId} = ?';
}
