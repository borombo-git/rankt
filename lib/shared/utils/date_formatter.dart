/// Relative date formatting utility.
abstract class DateFormatter {
  /// Returns a human-readable relative date string.
  ///
  /// - < 1 min → "Just now"
  /// - < 60 min → "{n} min ago"
  /// - < 24h AND same day → "{n} hours ago"
  /// - Yesterday (calendar day) → "Yesterday"
  /// - Otherwise → "Mar 10" format
  static String relative(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';

    final today = DateTime(now.year, now.month, now.day);
    final dateDay = DateTime(date.year, date.month, date.day);

    if (dateDay == today) {
      return '${diff.inHours} hours ago';
    }

    final yesterday = today.subtract(const Duration(days: 1));
    if (dateDay == yesterday) return 'Yesterday';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}
