import 'dart:async';
import 'dart:typed_data';

import 'package:headway/core/error/server_exception.dart';
import 'package:headway/core/utils/charset.dart';
import 'package:headway/domain/entities/feed_catalog.dart';
import 'package:http/http.dart' as http;

abstract interface class FeedRemoteDataSource {
  Future<({Uint8List bytes, String? contentType})> fetchFeed(String url);

  Future<Uint8List> fetchPage(String url);

  Future<String?> fetchPageHead(String url);
}

class FeedRemoteDataSourceImpl implements FeedRemoteDataSource {
  static const int _feedBytes = 8388608;
  static const int _pageBytes = 2097152;
  static const int _pageHeadBytes = 65536;

  static const String _desktopUserAgent = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36';
  static const String _mobileUserAgent = 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Mobile Safari/537.36';

  static const Map<String, String> _feedHeaders = {'Accept': 'application/rss+xml, application/atom+xml, application/xml, text/xml, text/html;q=0.9, */*;q=0.8', 'User-Agent': _desktopUserAgent};
  static const Map<String, String> _pageHeaders = {'Accept': 'text/html, application/xhtml+xml;q=0.9, */*;q=0.8', 'User-Agent': _mobileUserAgent};

  final http.Client _client;

  FeedRemoteDataSourceImpl(this._client);

  Future<({Uint8List bytes, String? contentType})?> _fetchLimited(String url, int maxBytes, Map<String, String> headers) async {
    final abort = Completer<void>();
    try {
      final response = await _client.send(http.AbortableRequest('GET', Uri.parse(url), abortTrigger: abort.future)..headers.addAll(headers)).timeout(FeedCatalog.feedTimeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        await response.stream.listen(null).cancel();
        return null;
      }
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in response.stream.timeout(FeedCatalog.feedTimeout)) {
        bytes.add(chunk);
        if (bytes.length >= maxBytes) break;
      }
      return (bytes: bytes.takeBytes(), contentType: response.headers['content-type']);
    } catch (_) {
      if (!abort.isCompleted) abort.complete();
      rethrow;
    }
  }

  @override
  Future<({Uint8List bytes, String? contentType})> fetchFeed(String url) async {
    final ({Uint8List bytes, String? contentType})? feed;
    try {
      feed = await _fetchLimited(url, _feedBytes, _feedHeaders);
    } catch (_) {
      throw ServerException('Could not reach $url.');
    }
    if (feed == null) throw ServerException('$url refused the request.');
    return feed;
  }

  @override
  Future<Uint8List> fetchPage(String url) async {
    final ({Uint8List bytes, String? contentType})? page;
    try {
      page = await _fetchLimited(url, _pageBytes, _pageHeaders);
    } catch (_) {
      throw ServerException('Could not reach $url.');
    }
    if (page == null) throw ServerException('$url refused the request.');
    return page.bytes;
  }

  @override
  Future<String?> fetchPageHead(String url) async {
    try {
      final head = await _fetchLimited(url, _pageHeadBytes, _pageHeaders);
      return head == null ? null : Charset.decode(head.bytes, contentType: head.contentType);
    } catch (_) {
      return null;
    }
  }
}
