import 'package:equatable/equatable.dart';
import 'package:headway/domain/entities/news_category.dart';
import 'package:headway/domain/entities/story_cluster.dart';

class NewsState extends Equatable {
  final bool isLoading;
  final bool isRefreshing;
  final bool showUnreadOnly;

  final String? errorMessage;

  final Map<NewsCategory, List<StoryCluster>> clusters;

  final Set<String> keptLinks;

  const NewsState({this.isLoading = true, this.isRefreshing = false, this.showUnreadOnly = false, this.errorMessage, this.clusters = const {}, this.keptLinks = const {}});

  List<StoryCluster> clustersFor(NewsCategory category) => showUnreadOnly ? [...?clusters[category]?.where((cluster) => cluster.isUnread || keptLinks.contains(cluster.lead.link))] : clusters[category] ?? const [];

  int unreadCount(NewsCategory category) => clusters[category]?.where((cluster) => cluster.isUnread).length ?? 0;

  NewsState copyWith({bool? isLoading, bool? isRefreshing, bool? showUnreadOnly, String? errorMessage, Map<NewsCategory, List<StoryCluster>>? clusters, Set<String>? keptLinks}) => NewsState(
    isLoading: isLoading ?? this.isLoading,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    showUnreadOnly: showUnreadOnly ?? this.showUnreadOnly,
    errorMessage: errorMessage,
    clusters: clusters ?? this.clusters,
    keptLinks: keptLinks ?? this.keptLinks,
  );

  @override
  List<Object?> get props => [isLoading, isRefreshing, showUnreadOnly, errorMessage, clusters, keptLinks];
}
