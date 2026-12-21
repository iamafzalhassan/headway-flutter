import 'package:headway/domain/entities/article_block.dart';

abstract final class ArticleRows {
  static const String _blockSeparator = '\n';
  static const String _kindSeparator = '|';

  static List<ArticleBlock> decode(String stored) => [
    for (final line in stored.split(_blockSeparator))
      if (line.indexOf(_kindSeparator) case final index when index > 0) ArticleBlock(kind: ArticleBlockKind.values.byName(line.substring(0, index)), text: line.substring(index + 1)),
  ];

  static String encode(List<ArticleBlock> blocks) => blocks.map((block) => '${block.kind.name}$_kindSeparator${block.text}').join(_blockSeparator);
}
