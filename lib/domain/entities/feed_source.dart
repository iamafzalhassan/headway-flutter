import 'package:equatable/equatable.dart';
import 'package:headway/domain/entities/news_category.dart';

class FeedSource extends Equatable {
  final bool enabled;
  final bool isDefault;

  final int? id;

  final String name;
  final String url;

  final NewsCategory category;

  const FeedSource({required this.enabled, required this.isDefault, this.id, required this.name, required this.url, required this.category});

  @override
  List<Object?> get props => [enabled, isDefault, id, name, url, category];
}
