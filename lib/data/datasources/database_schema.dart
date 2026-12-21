abstract final class DatabaseSchema {
  static const int version = 4;

  static const String columnArticle = 'article';
  static const String columnArticleFailedAt = 'article_failed_at';
  static const String columnCategory = 'category';
  static const String columnDetailsChecked = 'details_checked';
  static const String columnEnabled = 'enabled';
  static const String columnId = 'id';
  static const String columnImageUrl = 'image_url';
  static const String columnIsBookmarked = 'is_bookmarked';
  static const String columnIsDefault = 'is_default';
  static const String columnIsRead = 'is_read';
  static const String columnKey = 'key';
  static const String columnLink = 'link';
  static const String columnName = 'name';
  static const String columnPublishedAt = 'published_at';
  static const String columnSourceName = 'source_name';
  static const String columnSummary = 'summary';
  static const String columnTitle = 'title';
  static const String columnUrl = 'url';
  static const String columnValue = 'value';
  static const String columnWord = 'word';
  static const String databaseName = 'headway.db';
  static const String keyInstalledAt = 'installed_at';
  static const String keyLastRefreshAt = 'last_refresh_at';
  static const String keyRetentionDays = 'retention_days';
  static const String tableMuteWords = 'mute_words';
  static const String tableSettings = 'settings';
  static const String tableSources = 'sources';
  static const String tableStories = 'stories';
}
