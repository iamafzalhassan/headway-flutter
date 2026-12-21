import 'package:equatable/equatable.dart';

enum ArticleBlockKind { heading, listItem, paragraph, quote }

class ArticleBlock extends Equatable {
  final String text;

  final ArticleBlockKind kind;

  const ArticleBlock({required this.text, required this.kind});

  @override
  List<Object?> get props => [text, kind];
}
