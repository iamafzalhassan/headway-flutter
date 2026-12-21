abstract final class FeedDate {
  static const List<String> _months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];

  static const Map<String, int> _zoneMinutes = {
    'aedt': 660,
    'aest': 600,
    'bst': 60,
    'cdt': -300,
    'cest': 120,
    'cet': 60,
    'cst': -360,
    'edt': -240,
    'eest': 180,
    'eet': 120,
    'est': -300,
    'gmt': 0,
    'ist': 330,
    'jst': 540,
    'mdt': -360,
    'mst': -420,
    'pdt': -420,
    'pst': -480,
    'ut': 0,
    'utc': 0,
    'z': 0,
  };

  static final RegExp _rfc822 = RegExp(r'(\d{1,2})\s+([A-Za-z]{3})[A-Za-z]*\s+(\d{2,4})\s+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([+-]\d{2}:?\d{2}|[A-Za-z]{1,4})?');

  static DateTime? parse(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return DateTime.tryParse(trimmed)?.toUtc() ?? _parseRfc822(trimmed);
  }

  static DateTime? _parseRfc822(String value) {
    final match = _rfc822.firstMatch(value);
    if (match == null) return null;
    final month = _months.indexOf(match.group(2)!.toLowerCase());
    if (month < 0) return null;
    final rawYear = int.parse(match.group(3)!);
    final year = rawYear < 100 ? 2000 + rawYear : rawYear;
    final time = DateTime.utc(year, month + 1, int.parse(match.group(1)!), int.parse(match.group(4)!), int.parse(match.group(5)!), int.parse(match.group(6) ?? '0'));
    return time.subtract(_offset(match.group(7)));
  }

  static Duration _offset(String? zone) {
    if (zone == null) return Duration.zero;
    if (zone.startsWith('+') || zone.startsWith('-')) {
      final sign = zone.startsWith('-') ? -1 : 1;
      final digits = zone.replaceAll(':', '');
      return Duration(hours: sign * int.parse(digits.substring(1, 3)), minutes: sign * int.parse(digits.substring(3, 5)));
    }
    return Duration(minutes: _zoneMinutes[zone.toLowerCase()] ?? 0);
  }
}
