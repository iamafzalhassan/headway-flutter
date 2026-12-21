abstract final class RelativeTime {
  static const List<String> _months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];

  static String format(DateTime time, DateTime now) {
    final elapsed = now.difference(time);
    if (elapsed.inMinutes < 1) return 'JUST NOW';
    if (elapsed.inHours < 1) return '${elapsed.inMinutes}M AGO';
    if (elapsed.inDays < 1) return '${elapsed.inHours}H AGO';
    if (elapsed.inDays < 7) return '${elapsed.inDays}D AGO';
    final local = time.toLocal();
    return '${local.day} ${_months[local.month - 1]}';
  }
}
