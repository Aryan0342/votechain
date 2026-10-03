import 'package:intl/intl.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/election.dart';

/// Date/time and timing copy for election screens.
///
/// Dates follow the app's language (`Intl.defaultLocale` is set whenever the
/// voter switches language), so months and AM/PM read naturally in Urdu too.
abstract final class ElectionFormatters {
  /// Formats with [pattern]; falls back to English if the language's date data
  /// is not available (it should always be, see `main.dart`).
  static String _format(String pattern, DateTime value) {
    final local = value.toLocal();
    try {
      return DateFormat(pattern).format(local);
    } catch (_) {
      return DateFormat(pattern, 'en').format(local);
    }
  }

  /// `Nov 1, 2024`
  static String date(DateTime value) =>
      _format(_isUrdu ? 'd MMM y' : 'MMM d, y', value);

  /// Urdu is written right to left: day first, and no comma between digits.
  static bool get _isUrdu => Intl.getCurrentLocale().startsWith('ur');

  /// `Nov 1` (year omitted).
  static String shortDate(DateTime value) =>
      _format(_isUrdu ? 'd MMM' : 'MMM d', value);

  /// `08:05 PM`
  static String time(DateTime value) {
    final text = _format('hh:mm a', value);
    // Keep "08:40 PM" together as one left-to-right unit inside Urdu text.
    if (!_isUrdu) return text;
    final lri = String.fromCharCode(0x2066);
    final pdi = String.fromCharCode(0x2069);
    return '$lri$text$pdi';
  }

  /// `Nov 1, 2024 • 08:00 AM`
  static String dateTime(DateTime value) => '${date(value)} • ${time(value)}';

  /// Compact duration: `2d 4h`, `14h 20m`, `20m`, `<1m` (spelled out in Urdu).
  static String duration(AppLocalizations l10n, Duration value) {
    if (value.isNegative) return l10n.durationUnderMinute;
    final days = value.inDays;
    final hours = value.inHours % 24;
    final minutes = value.inMinutes % 60;
    if (days > 0) {
      return hours > 0
          ? l10n.durationDaysHours(days, hours)
          : l10n.durationDays(days);
    }
    if (value.inHours > 0) {
      return minutes > 0
          ? l10n.durationHoursMinutes(value.inHours, minutes)
          : l10n.durationHours(value.inHours);
    }
    if (value.inMinutes > 0) return l10n.durationMinutes(value.inMinutes);
    return l10n.durationUnderMinute;
  }

  /// Card timing line: "Ends in …", "Starts in …", "Ended …", "Closed".
  static String timing(AppLocalizations l10n, Election election, DateTime now) {
    switch (election.phase) {
      case ElectionPhase.active:
        return l10n.electionEndsIn(
          duration(l10n, election.endDate.difference(now)),
        );
      case ElectionPhase.upcoming:
        return l10n.electionStartsIn(
          duration(l10n, election.startDate.difference(now)),
        );
      case ElectionPhase.ended:
        return l10n.electionEndedOn(shortDate(election.endDate));
      case ElectionPhase.closed:
        return l10n.phaseClosed;
    }
  }

  /// Human label for a phase.
  static String phaseLabel(AppLocalizations l10n, ElectionPhase phase) {
    switch (phase) {
      case ElectionPhase.active:
        return l10n.phaseActive;
      case ElectionPhase.upcoming:
        return l10n.phaseUpcoming;
      case ElectionPhase.ended:
        return l10n.phaseEnded;
      case ElectionPhase.closed:
        return l10n.phaseClosed;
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
