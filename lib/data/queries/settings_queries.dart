import 'package:headway/data/datasources/database_schema.dart';

abstract final class SettingsQueries {
  static const String read = 'SELECT ${DatabaseSchema.columnValue} FROM ${DatabaseSchema.tableSettings} WHERE ${DatabaseSchema.columnKey} = ?';
  static const String write = 'INSERT OR REPLACE INTO ${DatabaseSchema.tableSettings} (${DatabaseSchema.columnKey}, ${DatabaseSchema.columnValue}) VALUES (?, ?)';
}
