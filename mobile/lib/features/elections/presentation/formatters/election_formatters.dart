import '../../domain/entities/election.dart';

/// Date/time and timing copy for election screens (no `intl` dependency).
abstract final class ElectionFormatters {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// `Nov 1, 2024`
  static String date(DateTime value) {
    final local = value.toLocal();
    return '${_months[local.month - 1]} ${local.day}, ${local.year}';
  }

  /// `Nov 1` (year omitted).
  static String shortDate(DateTime value) {
    final local = value.toLocal();
    return '${_months[local.month - 1]} ${local.day}';
  }

  /// `08:05 PM`
  static String time(DateTime value) {
    final local = value.toLocal();
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour < 12 ? 'AM' : 'PM';
    return '${hour12.toString().padLeft(2, '0')}:$minute $period';
  }

  /// `Nov 1, 2024 • 08:00 AM`
  static String dateTime(DateTime value) => '${date(value)} • ${time(value)}';

  /// Compact duration: `2d 4h`, `14h 20m`, `20m`, `<1m`.
  static String duration(Duration value) {
    if (value.isNegative) return '<1m';
    final days = value.inDays;
    final hours = value.inHours % 24;
    final minutes = value.inMinutes % 60;
    if (days > 0) return hours > 0 ? '${days}d ${hours}h' : '${days}d';
    if (value.inHours > 0) {
      return minutes > 0 ? '${value.inHours}h ${minutes}m' : '${value.inHours}h';
    }
    if (value.inMinutes > 0) return '${value.inMinutes}m';
    return '<1m';
  }

  /// Card timing line: "Ends in …", "Starts in …", "Ended …", "Closed".
  static String timing(Election election, DateTime now) {
    switch (election.phase) {
      case ElectionPhase.active:
        return 'Ends in ${duration(election.endDate.difference(now))}';
      case ElectionPhase.upcoming:
        return 'Starts in ${duration(election.startDate.difference(now))}';
      case ElectionPhase.ended:
        return 'Ended ${shortDate(election.endDate)}';
      case ElectionPhase.closed:
        return 'Closed';
    }
  }

  /// Human label for a phase.
  static String phaseLabel(ElectionPhase phase) {
    switch (phase) {
      case ElectionPhase.active:
        return 'Active';
      case ElectionPhase.upcoming:
        return 'Upcoming';
      case ElectionPhase.ended:
        return 'Ended';
      case ElectionPhase.closed:
        return 'Closed';
    }
  }

  /// Shortens a hash to `abcd1234…wxyz5678`.
  static String truncateHash(String hash, {int keep = 8}) {
    if (hash.length <= keep * 2 + 1) return hash;
    return '${hash.substring(0, keep)}…${hash.substring(hash.length - keep)}';
  }

  /// `45.5%` / `50%`
  static String percentage(double value) {
    final rounded = (value * 10).roundToDouble() / 10;
    return rounded == rounded.roundToDouble()
        ? '${rounded.toInt()}%'
        : '${rounded.toStringAsFixed(1)}%';
  }
}
