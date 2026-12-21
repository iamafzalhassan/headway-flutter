import 'package:headway/domain/entities/feed_source.dart';
import 'package:headway/domain/entities/news_category.dart';

abstract final class FeedCatalog {
  static const int defaultRetentionDays = 7;
  static const int maxPageFetches = 40;
  static const int maxSummaryLength = 700;
  static const int maxSummaryParagraphs = 4;
  static const int minSummaryLength = 120;
  static const int pageFetchConcurrency = 4;

  static const String googleNewsHost = 'news.google.com';

  static const List<FeedSource> defaultSources = [
    FeedSource(category: NewsCategory.tech, enabled: true, isDefault: true, name: 'The Verge', url: 'https://www.theverge.com/rss/index.xml'),
    FeedSource(category: NewsCategory.tech, enabled: true, isDefault: true, name: 'Ars Technica', url: 'https://feeds.arstechnica.com/arstechnica/index'),
    FeedSource(category: NewsCategory.tech, enabled: true, isDefault: true, name: 'TechCrunch', url: 'https://techcrunch.com/feed/'),
    FeedSource(category: NewsCategory.tech, enabled: true, isDefault: true, name: 'Engadget', url: 'https://www.engadget.com/rss.xml'),
    FeedSource(category: NewsCategory.tech, enabled: true, isDefault: true, name: 'MIT Technology Review', url: 'https://www.technologyreview.com/feed/'),
    FeedSource(category: NewsCategory.tech, enabled: true, isDefault: true, name: 'GSMArena', url: 'https://www.gsmarena.com/rss-news-reviews.php3'),
    FeedSource(category: NewsCategory.tech, enabled: true, isDefault: true, name: 'Electrek', url: 'https://electrek.co/feed/'),
    FeedSource(category: NewsCategory.tech, enabled: true, isDefault: true, name: 'ArenaEV', url: 'https://www.arenaev.com/rss-articles.php3'),
    FeedSource(category: NewsCategory.entertainment, enabled: true, isDefault: true, name: 'Variety Film', url: 'https://variety.com/v/film/feed/'),
    FeedSource(category: NewsCategory.entertainment, enabled: true, isDefault: true, name: 'Variety TV', url: 'https://variety.com/v/tv/feed/'),
    FeedSource(category: NewsCategory.entertainment, enabled: true, isDefault: true, name: 'THR Movies', url: 'https://www.hollywoodreporter.com/c/movies/feed/'),
    FeedSource(category: NewsCategory.entertainment, enabled: true, isDefault: true, name: 'THR TV', url: 'https://www.hollywoodreporter.com/c/tv/feed/'),
    FeedSource(category: NewsCategory.entertainment, enabled: true, isDefault: true, name: 'Deadline', url: 'https://deadline.com/feed/'),
    FeedSource(category: NewsCategory.entertainment, enabled: true, isDefault: true, name: 'Collider', url: 'https://collider.com/feed/'),
    FeedSource(category: NewsCategory.gaming, enabled: true, isDefault: true, name: 'PC Gamer', url: 'https://www.pcgamer.com/rss/'),
    FeedSource(category: NewsCategory.gaming, enabled: true, isDefault: true, name: 'Rock Paper Shotgun', url: 'https://www.rockpapershotgun.com/feed'),
    FeedSource(category: NewsCategory.gaming, enabled: true, isDefault: true, name: 'PCGamesN', url: 'https://www.pcgamesn.com/mainrss.xml'),
    FeedSource(category: NewsCategory.gaming, enabled: true, isDefault: true, name: 'GamesIndustry.biz', url: 'https://www.gamesindustry.biz/feed'),
    FeedSource(category: NewsCategory.conspiracy, enabled: true, isDefault: true, name: "The People's Voice", url: 'https://news.google.com/rss/search?q=site:thepeoplesvoice.tv+when:7d&hl=en-US&gl=US&ceid=US:en'),
    FeedSource(category: NewsCategory.conspiracy, enabled: true, isDefault: true, name: 'Activist Post', url: 'https://www.activistpost.com/feed'),
    FeedSource(category: NewsCategory.conspiracy, enabled: true, isDefault: true, name: 'Global Research', url: 'https://www.globalresearch.ca/feed'),
    FeedSource(category: NewsCategory.conspiracy, enabled: true, isDefault: true, name: 'Vigilant Citizen', url: 'https://vigilantcitizen.com/feed/'),
    FeedSource(category: NewsCategory.conspiracy, enabled: true, isDefault: true, name: 'The Daily Grail', url: 'https://www.dailygrail.com/feed/'),
    FeedSource(category: NewsCategory.conspiracy, enabled: true, isDefault: true, name: 'The Black Vault', url: 'https://www.theblackvault.com/documentarchive/feed/'),
    FeedSource(category: NewsCategory.conspiracy, enabled: true, isDefault: true, name: 'ZeroHedge', url: 'https://www.zerohedge.com/fullrss2.xml'),
    FeedSource(category: NewsCategory.geopolitics, enabled: true, isDefault: true, name: 'Foreign Policy', url: 'https://foreignpolicy.com/feed/'),
    FeedSource(category: NewsCategory.geopolitics, enabled: true, isDefault: true, name: 'The Diplomat', url: 'https://thediplomat.com/feed/'),
    FeedSource(category: NewsCategory.geopolitics, enabled: true, isDefault: true, name: 'Al Jazeera', url: 'https://www.aljazeera.com/xml/rss/all.xml'),
    FeedSource(category: NewsCategory.geopolitics, enabled: true, isDefault: true, name: 'BBC World', url: 'https://www.bbc.co.uk/news/world/rss.xml'),
    FeedSource(category: NewsCategory.geopolitics, enabled: true, isDefault: true, name: 'Rest of World', url: 'https://restofworld.org/feed/latest/'),
    FeedSource(category: NewsCategory.geopolitics, enabled: true, isDefault: true, name: 'The Record', url: 'https://therecord.media/feed'),
    FeedSource(category: NewsCategory.geopolitics, enabled: true, isDefault: true, name: 'Defense One', url: 'https://www.defenseone.com/rss/all/'),
  ];

  static const List<int> retentionOptions = [3, 7, 14, 30];

  static const List<String> defaultMuteWords = [
    '% off',
    'album',
    'albums',
    'best deals',
    'black friday deals',
    'buying guide',
    'concert',
    'concerts',
    'coupon',
    'deal:',
    'deal alert',
    'deals:',
    'giveaway',
    'grammy',
    'grammys',
    'lowest price',
    'music video',
    'on sale',
    'partner content',
    'prime day',
    'promo code',
    'save \$',
    'setlist',
    'sponsored',
    'tips and tricks',
  ];
  static const List<String> muteWordsAddedInVersion3 = ['deal:'];

  static const Duration articleRetryInterval = Duration(hours: 12);
  static const Duration feedTimeout = Duration(seconds: 10);
  static const Duration mergeWindow = Duration(hours: 24);
  static const Duration refreshInterval = Duration(minutes: 15);
}
