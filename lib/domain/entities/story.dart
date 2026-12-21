import 'package:equatable/equatable.dart';
import 'package:headway/domain/entities/news_category.dart';

class Story extends Equatable {
  final bool isBookmarked;
  final bool isRead;

  final String link;
  final String sourceName;
  final String summary;
  final String title;
  final String? imageUrl;

  final DateTime publishedAt;

  final NewsCategory category;

  const Story({this.isBookmarked = false, this.isRead = false, required this.link, required this.sourceName, required this.summary, required this.title, this.imageUrl, required this.publishedAt, required this.category});

  Story copyWith({bool? isBookmarked, bool? isRead, String? summary, String? imageUrl, DateTime? publishedAt}) => Story(
    isBookmarked: isBookmarked ?? this.isBookmarked,
    isRead: isRead ?? this.isRead,
    link: link,
    sourceName: sourceName,
    summary: summary ?? this.summary,
    title: title,
    imageUrl: imageUrl ?? this.imageUrl,
    publishedAt: publishedAt ?? this.publishedAt,
    category: category,
  );

  @override
  List<Object?> get props => [isBookmarked, isRead, link, sourceName, summary, title, imageUrl, publishedAt, category];
}
