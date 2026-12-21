import 'package:equatable/equatable.dart';
import 'package:headway/domain/entities/story.dart';

class StoryCluster extends Equatable {
  final List<Story> related;

  final Story lead;

  const StoryCluster({this.related = const [], required this.lead});

  bool get isUnread => !lead.isRead || related.any((story) => !story.isRead);

  int get otherSourceCount => {for (final story in related) story.sourceName}.difference({lead.sourceName}).length;

  List<String> get links => [lead.link, for (final story in related) story.link];

  DateTime get latestAt => related.fold(lead.publishedAt, (latest, story) => story.publishedAt.isAfter(latest) ? story.publishedAt : latest);

  StoryCluster asRead() => isUnread ? StoryCluster(lead: lead.copyWith(isRead: true), related: [for (final story in related) story.copyWith(isRead: true)]) : this;

  StoryCluster withBookmark(String link, bool isBookmarked) => lead.link == link && lead.isBookmarked != isBookmarked
      ? StoryCluster(
          lead: lead.copyWith(isBookmarked: isBookmarked),
          related: related,
        )
      : this;

  @override
  List<Object?> get props => [related, lead];
}
