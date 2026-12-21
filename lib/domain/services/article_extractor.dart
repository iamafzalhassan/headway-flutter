import 'package:headway/domain/entities/article_block.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

abstract final class ArticleExtractor {
  static const int _minArticleLength = 500;
  static const int _minParagraphLength = 25;

  static const Set<String> _noiseTags = {'aside', 'audio', 'button', 'figcaption', 'figure', 'footer', 'form', 'header', 'iframe', 'img', 'nav', 'noscript', 'picture', 'script', 'select', 'style', 'svg', 'template', 'video'};

  static final RegExp _junkLine = RegExp(r'^(the post .* appeared first on|continue reading|read more|read the full|this article originally appeared|advertisement|related:|sign up for|subscribe to)', caseSensitive: false);
  static final RegExp _keepHint = RegExp(r'article|body|content|entry|main|post|story|text', caseSensitive: false);
  static final RegExp _noiseHint = RegExp(
    r'\bads?\b|advert|author|banner|breadcrumb|byline|caption|comment|cookie|disclaimer|footer|gallery|menu|modal|more-|nav|newsletter|outbrain|popup|promo|recirc|recommend|related|share|sidebar|signup|social|sponsor|subscribe|tags|taboola|toolbar|trending|widget',
    caseSensitive: false,
  );
  static final RegExp _whitespace = RegExp(r'\s+');

  static List<ArticleBlock> extract(String html) {
    final document = html_parser.parse(html);
    final body = document.body;
    if (body == null) return const [];
    _removeNoise(body);
    final container = _bestContainer(body);
    if (container == null) return const [];
    final blocks = <ArticleBlock>[];
    _collect(container, blocks);
    final paragraphLength = blocks.where((block) => block.kind == ArticleBlockKind.paragraph).fold(0, (total, block) => total + block.text.length);
    return paragraphLength < _minArticleLength ? const [] : blocks;
  }

  static void _removeNoise(Element root) {
    for (final element in root.querySelectorAll('*').toList()) {
      final hints = '${element.className} ${element.id}';
      final isNoise = _noiseTags.contains(element.localName) || element.attributes['aria-hidden'] == 'true' || (_noiseHint.hasMatch(hints) && !_keepHint.hasMatch(hints));
      if (isNoise) element.remove();
    }
  }

  static Element? _bestContainer(Element root) {
    final scores = <Element, int>{};
    for (final paragraph in root.querySelectorAll('p')) {
      final length = _clean(paragraph.text).length;
      if (length < _minParagraphLength) continue;
      final parent = paragraph.parent;
      if (parent == null) continue;
      scores[parent] = (scores[parent] ?? 0) + length;
      final grandparent = parent.parent;
      if (grandparent != null) scores[grandparent] = (scores[grandparent] ?? 0) + length ~/ 2;
    }
    if (scores.isEmpty) return null;
    return scores.entries.reduce((best, entry) => entry.value > best.value ? entry : best).key;
  }

  static void _collect(Element element, List<ArticleBlock> blocks) {
    for (final child in element.children) {
      final kind = switch (child.localName) {
        'p' => ArticleBlockKind.paragraph,
        'h2' || 'h3' || 'h4' => ArticleBlockKind.heading,
        'blockquote' => ArticleBlockKind.quote,
        'li' => ArticleBlockKind.listItem,
        _ => null,
      };
      if (kind == null) {
        _collect(child, blocks);
        continue;
      }
      final text = _clean(child.text);
      if (text.isEmpty || _junkLine.hasMatch(text) || (blocks.isNotEmpty && blocks.last.text == text)) continue;
      blocks.add(ArticleBlock(kind: kind, text: text));
    }
  }

  static String _clean(String text) => text.replaceAll(_whitespace, ' ').trim();
}
