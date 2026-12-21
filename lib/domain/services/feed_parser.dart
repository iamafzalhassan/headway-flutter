import 'package:headway/core/utils/html_text.dart';
import 'package:headway/domain/entities/feed_catalog.dart';
import 'package:headway/domain/entities/feed_source.dart';
import 'package:headway/domain/entities/story.dart';
import 'package:headway/domain/services/feed_date.dart';
import 'package:headway/domain/services/image_url.dart';
import 'package:xml/xml.dart';

abstract final class FeedParser {
  static const List<String> _rssImageElements = ['media:content', 'media:thumbnail', 'enclosure'];
  static const List<String> _trackingPrefixes = ['utm_'];

  static const Set<String> _trackingKeys = {'cmpid', 'fbclid', 'gclid', 'mc_cid', 'mc_eid', 'ref', 'ref_src', 'smid', 'taid'};

  static final RegExp _leadingPunctuation = RegExp(r'^[\s.:|\-–—]+');

  static List<Story> parse(String body, FeedSource source, DateTime fetchedAt) {
    final XmlDocument document;
    try {
      document = XmlDocument.parse(body.trimLeft());
    } on XmlException catch (error) {
      throw FormatException(error.message);
    }
    final root = document.rootElement;
    if (root.localName == 'feed') return root.childElements.where((element) => element.localName == 'entry').map((entry) => _atomStory(entry, source, fetchedAt)).nonNulls.toList();
    if (root.localName != 'rss' && root.localName != 'RDF') throw const FormatException('Not a feed');
    return document.descendantElements.where((element) => element.localName == 'item').map((item) => _rssStory(item, source, fetchedAt)).nonNulls.toList();
  }

  static Story? _atomStory(XmlElement entry, FeedSource source, DateTime fetchedAt) {
    final content = _text(entry, 'content');
    final summary = _text(entry, 'summary');
    final thumbnail = entry.childElements.where((element) => element.qualifiedName == 'media:thumbnail').firstOrNull?.getAttribute('url');
    return _story(
      body: summary.isNotEmpty ? summary : content,
      image: thumbnail ?? HtmlText.firstImage(content.isNotEmpty ? content : summary),
      link: _atomLink(entry) ?? '',
      publishedAt: FeedDate.parse(_text(entry, 'published')) ?? FeedDate.parse(_text(entry, 'updated')) ?? fetchedAt,
      publisher: '',
      rawTitle: _text(entry, 'title'),
      source: source,
    );
  }

  static String? _atomLink(XmlElement entry) {
    final links = entry.childElements.where((element) => element.localName == 'link').toList();
    final alternate = links.where((link) => (link.getAttribute('rel') ?? 'alternate') == 'alternate').firstOrNull ?? links.firstOrNull;
    return alternate?.getAttribute('href')?.trim();
  }

  static Story? _rssStory(XmlElement item, FeedSource source, DateTime fetchedAt) {
    final guid = item.childElements.where((element) => element.localName == 'guid').firstOrNull;
    final guidLink = guid != null && guid.getAttribute('isPermaLink') != 'false' && guid.innerText.trim().startsWith('http') ? guid.innerText.trim() : '';
    final content = _text(item, 'content:encoded');
    final description = _text(item, 'description');
    return _story(
      body: description.isNotEmpty ? description : content,
      image: _rssImage(item) ?? HtmlText.firstImage(content.isNotEmpty ? content : description),
      link: _text(item, 'link').isNotEmpty ? _text(item, 'link') : guidLink,
      publishedAt: FeedDate.parse(_text(item, 'pubDate')) ?? FeedDate.parse(_text(item, 'dc:date')) ?? fetchedAt,
      publisher: _text(item, 'source'),
      rawTitle: _text(item, 'title'),
      source: source,
    );
  }

  static String _text(XmlElement element, String qualifiedName) => element.childElements.where((child) => child.qualifiedName == qualifiedName).firstOrNull?.innerText.trim() ?? '';

  static String? _rssImage(XmlElement item) {
    String? best;
    var bestWidth = -1;
    for (final name in _rssImageElements) {
      for (final element in item.descendantElements.where((element) => element.qualifiedName == name)) {
        final url = element.getAttribute('url')?.trim();
        final medium = element.getAttribute('medium');
        final type = element.getAttribute('type');
        final isImage = medium == 'image' || (type?.startsWith('image') ?? false) || (medium == null && type == null);
        final width = int.tryParse(element.getAttribute('width') ?? '') ?? 0;
        if (url != null && url.isNotEmpty && isImage && width > bestWidth) {
          best = url;
          bestWidth = width;
        }
      }
    }
    return best;
  }

  static Story? _story({required String body, required String? image, required String link, required DateTime publishedAt, required String publisher, required String rawTitle, required FeedSource source}) {
    final cleanLink = _normalizeLink(link);
    final title = _stripPublisher(HtmlText.toPlain(rawTitle), publisher);
    if (cleanLink == null || title.isEmpty) return null;
    final plain = HtmlText.toPlain(body);
    final summary = _shorten(plain.startsWith(title) ? plain.substring(title.length).replaceFirst(_leadingPunctuation, '') : plain);
    final isAggregated = Uri.parse(cleanLink).host == FeedCatalog.googleNewsHost;
    return Story(category: source.category, imageUrl: _resolve(image, cleanLink), link: cleanLink, publishedAt: publishedAt, sourceName: source.name, summary: isAggregated ? '' : summary, title: title);
  }

  static String? _normalizeLink(String link) {
    final uri = Uri.tryParse(link.trim());
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https')) || uri.host.isEmpty) return null;
    if (uri.host == FeedCatalog.googleNewsHost) return uri.toString();
    final query = {
      for (final entry in uri.queryParameters.entries)
        if (!_trackingKeys.contains(entry.key.toLowerCase()) && !_trackingPrefixes.any((prefix) => entry.key.toLowerCase().startsWith(prefix))) entry.key: entry.value,
    };
    final path = uri.path.length > 1 && uri.path.endsWith('/') ? uri.path.substring(0, uri.path.length - 1) : uri.path;
    return Uri(scheme: uri.scheme, host: uri.host.toLowerCase(), port: uri.hasPort && uri.port != 443 && uri.port != 80 ? uri.port : null, path: path, queryParameters: query.isEmpty ? null : query).toString();
  }

  static String _stripPublisher(String title, String publisher) {
    final index = publisher.isEmpty ? -1 : title.lastIndexOf(' - $publisher');
    return index > 0 ? title.substring(0, index).trim() : title;
  }

  static String _shorten(String text) {
    final kept = <String>[];
    var length = 0;
    for (final paragraph in text.split('\n\n')) {
      kept.add(paragraph);
      length += paragraph.length;
      if (length >= FeedCatalog.maxSummaryLength || kept.length == FeedCatalog.maxSummaryParagraphs) break;
    }
    return kept.join('\n\n');
  }

  static String? _resolve(String? url, String link) {
    if (url == null || url.isEmpty) return null;
    final reference = Uri.tryParse(url);
    final resolved = reference == null ? null : Uri.tryParse(link)?.resolveUri(reference);
    return resolved != null && (resolved.isScheme('http') || resolved.isScheme('https')) ? ImageUrl.sharpen(resolved).toString() : null;
  }
}
