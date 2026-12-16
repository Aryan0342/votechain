/// Why an email address was rejected.
enum EmailIssue {
  empty,
  space,
  missingAt,
  extraAt,
  missingName,
  missingDomain,
  incompleteDomain,
  dots,
  invalidCharacters,
  tooLong,
}

/// Email address checks, run while the voter types and again on submit.
///
/// The server runs its own full check, so these only have to explain the
/// mistake; they must not reject ordinary addresses the server accepts.
abstract final class EmailAddresses {
  static const _maxLength = 254;
  static const _maxNameLength = 64;

  static final _nameCharacters = RegExp(r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+$");
  static final _domainCharacters = RegExp(r'^[A-Za-z0-9.-]+$');
  static final _domainPart =
      RegExp(r'^[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?$');
  static final _ending = RegExp(r'^([A-Za-z]{2,63}|xn--[A-Za-z0-9-]{2,59})$');

  /// Why [value] is not a valid email address, or null when it is fine.
  /// Spaces at the start and end are ignored: they are removed on submit.
  static EmailIssue? check(String value) {
    final email = value.trim();
    if (email.isEmpty) return EmailIssue.empty;
    if (email.contains(RegExp(r'\s'))) return EmailIssue.space;

    final parts = email.split('@');
    if (parts.length > 2) return EmailIssue.extraAt;

    final name = parts.first;
    if (name.isEmpty) return EmailIssue.missingName;
    if (!_nameCharacters.hasMatch(name)) return EmailIssue.invalidCharacters;
    if (_hasMisplacedDot(name)) return EmailIssue.dots;
    if (parts.length == 1) return EmailIssue.missingAt;

    final domain = parts.last;
    if (domain.isEmpty) return EmailIssue.missingDomain;
    if (!_domainCharacters.hasMatch(domain)) {
      return EmailIssue.invalidCharacters;
    }
    if (domain.startsWith('.') || domain.contains('..')) return EmailIssue.dots;

    final labels = domain.split('.');
    if (labels.length < 2 || !_ending.hasMatch(labels.last)) {
      return EmailIssue.incompleteDomain;
    }
    if (!labels.every(_domainPart.hasMatch)) {
      return EmailIssue.invalidCharacters;
    }
    if (email.length > _maxLength || name.length > _maxNameLength) {
      return EmailIssue.tooLong;
    }
    return null;
  }

  static bool _hasMisplacedDot(String name) =>
      name.startsWith('.') || name.endsWith('.') || name.contains('..');

  /// The English message the app translates (see `l10n/error_messages.dart`).
  static String message(EmailIssue issue) {
    switch (issue) {
      case EmailIssue.empty:
        return 'Email address is required.';
      case EmailIssue.space:
        return 'Email address cannot contain spaces.';
      case EmailIssue.missingAt:
        return 'Email address must contain @, for example name@gmail.com.';
      case EmailIssue.extraAt:
        return 'Email address can contain only one @.';
      case EmailIssue.missingName:
        return 'Email address needs a name before the @.';
      case EmailIssue.missingDomain:
        return 'Email address needs a domain after the @, for example gmail.com.';
      case EmailIssue.incompleteDomain:
        return 'Email address is incomplete. It must end like gmail.com or yahoo.com.';
      case EmailIssue.dots:
        return 'Email address has a dot in the wrong place.';
      case EmailIssue.invalidCharacters:
        return 'Email address contains a character that is not allowed.';
      case EmailIssue.tooLong:
        return 'Email address is too long.';
    }
  }
}
