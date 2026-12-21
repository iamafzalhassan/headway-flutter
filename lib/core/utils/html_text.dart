import 'package:html/parser.dart' as html_parser;

abstract final class HtmlText {
  static const List<String> _imageSelectors = ['meta[property="og:image"]', 'meta[property="og:image:url"]', 'meta[name="twitter:image"]'];
  static const List<String> _metaSelectors = ['meta[property="og:description"]', 'meta[name="twitter:description"]', 'meta[name="description"]'];

  static final RegExp _blockBreak = RegExp(r'<br\s*/?>|</p>|</div>|</li>|</h[1-6]>|</blockquote>', caseSensitive: false);
  static final RegExp _footer = RegExp(r'^(the post .* appeared first on|continue reading|read more|read the full|this article originally appeared)', caseSensitive: false);
  static final RegExp _paragraphBreak = RegExp(r'\n\s*\n');
  static final RegExp _trailingEllipsis = RegExp(r'\s*\[(…|\.\.\.|&#8230;)\]\s*$');
  static final RegExp _whitespace = RegExp(r'\s+');

  static String? firstImage(String html) {
    final source = html_parser.parseFragment(html).querySelector('img')?.attributes['src']?.trim();
    return source == null || source.isEmpty ? null : source;
  }

  static String? metaDescription(String html) {
    final document = html_parser.parse(html);
    for (final selector in _metaSelectors) {
      final content = document.querySelector(selector)?.attributes['content']?.trim();
      if (content != null && content.isNotEmpty) return toPlain(content);
    }
    return null;
  }

  static String? metaImage(String html, String pageLink) {
    final document = html_parser.parse(html);
    for (final selector in _imageSelectors) {
      final content = document.querySelector(selector)?.attributes['content']?.trim();
      final reference = content == null || content.isEmpty ? null : Uri.tryParse(content);
      final resolved = reference == null ? null : Uri.tryParse(pageLink)?.resolveUri(reference);
      if (resolved != null && (resolved.isScheme('http') || resolved.isScheme('https'))) return resolved.toString();
    }
    return null;
  }

  static String toPlain(String html) {
    final text = html_parser.parseFragment(html.replaceAll(_blockBreak, '\n\n')).text ?? '';
    return text.split(_paragraphBreak).map((paragraph) => paragraph.replaceAll(_whitespace, ' ').replaceAll(_trailingEllipsis, '…').trim()).where((paragraph) => paragraph.isNotEmpty && !_footer.hasMatch(paragraph)).join('\n\n');
  }
}
