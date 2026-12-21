import 'package:equatable/equatable.dart';
import 'package:headway/domain/entities/article_block.dart';

enum ArticleStatus { failed, loaded, loading, unavailable }

class ArticleState extends Equatable {
  final List<ArticleBlock> blocks;

  final ArticleStatus status;

  const ArticleState({this.blocks = const [], this.status = ArticleStatus.loading});

  @override
  List<Object?> get props => [blocks, status];
}
