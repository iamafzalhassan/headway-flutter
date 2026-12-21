abstract final class ImageUrl {
  static const int _bbcWidth = 976;
  static const int _targetWidth = 1200;

  static const String _bbcHost = 'bbci.co.uk';

  static const Set<String> _signatureKeys = {'s', 'sig', 'signature', 'token'};
  static const Set<String> _sizeKeys = {'h', 'height', 'resize', 'w', 'width'};

  static final RegExp _bbcSize = RegExp(r'/(ace/standard|news)/\d{2,4}/');
  static final RegExp _wordPressSize = RegExp(r'-\d{2,4}x\d{2,4}(?=\.(?:jpe?g|png|webp|gif)$)', caseSensitive: false);

  static Uri sharpen(Uri uri) {
    final unsized = uri.path.replaceFirst(_wordPressSize, '');
    final path = uri.host.endsWith(_bbcHost) ? unsized.replaceFirstMapped(_bbcSize, (match) => '/${match[1]}/$_bbcWidth/') : unsized;
    final parameters = uri.queryParameters;
    final width = int.tryParse(parameters['w'] ?? parameters['width'] ?? '');
    final isSmall = parameters.containsKey('resize') || (width != null && width < _targetWidth);
    if (!isSmall || parameters.keys.any(_signatureKeys.contains)) return uri.replace(path: path);
    return uri.replace(
      path: path,
      queryParameters: {
        for (final entry in parameters.entries)
          if (!_sizeKeys.contains(entry.key)) entry.key: entry.value,
        'w': '$_targetWidth',
      },
    );
  }
}
