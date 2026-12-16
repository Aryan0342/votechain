import 'dart:math' as math;

import '../domain/ocr_result.dart';
import 'ocr_debug_logger.dart';
import 'recognized_ocr_document.dart';

enum _Label { name, father, husband, dob, issue, expiry, gender, identity }

/// Reads the fields of a Pakistani CNIC from recognized text.
///
/// Values are found by their place on the card: directly below their label (or
/// right next to it). What cannot be read is left empty: a missing value is
/// typed in by the voter, a made-up one goes unnoticed.
class CnicParser {
  const CnicParser();

  /// Digits and the letters they are commonly misread as.
  static const String _d = '[0-9OQDILSBZG]';
  static const Map<String, String> _digitFor = {
    'O': '0',
    'Q': '0',
    'D': '0',
    'I': '1',
    'L': '1',
    'S': '5',
    'B': '8',
    'Z': '2',
    'G': '6',
  };

  static final RegExp _cnicPattern = RegExp(
    '(?<![0-9A-Z])($_d{5})[\\s\\-._]*($_d{7})[\\s\\-._]*($_d)(?![0-9A-Z])',
  );
  static final RegExp _digitToken = RegExp('^(?:$_d|[\\-._])+\$');
  static final RegExp _datePattern = RegExp(
    '(?<![0-9A-Z])($_d{1,2})\\s?[./\\-,]\\s?($_d{1,2})\\s?[./\\-,]\\s?'
    '($_d{4}|$_d{2})(?![0-9A-Z])',
  );
  static final RegExp _genderPattern = RegExp(r'^(FEMALE|MALE|F|M|X)\b');
  static final RegExp _nameWord = RegExp(r"^[A-Za-z][A-Za-z'\-]*$");

  static final Map<_Label, RegExp> _labelPatterns = {
    _Label.father: _label(r"F[AO](?:TH|ILH|IH)ER(?:'?S)?\s*NAME|S\s*/\s*O|SO"),
    _Label.husband: _label(r"HUSBAND(?:'?S)?\s*NAME|W\s*/\s*O|WO"),
    _Label.name: _label(r'(?:FULL\s*)?NAM[EF]|NAAM|NANE'),
    _Label.dob: _label(
      r'D[AO][TL]E\s*OF\s*BIRTH|D[. ]?O[. ]?B|BIRTH\s*DATE|BIRTH',
    ),
    _Label.issue: _label(
      r'D[AO][TL]E\s*OF\s*ISSUE|ISSUE\s*DATE|ISSUED(?:\s*ON)?|DOI',
    ),
    _Label.expiry: _label(
      r'D[AO][TL]E\s*OF\s*EXPIRY|EXPIRY\s*DATE|EXPIRES?(?:\s*ON)?|'
      r'VALID\s*UP\s*TO|VALID\s*THRU|DOE',
    ),
    _Label.gender: _label(r'GENDER|SEX|GENDFR|GENDEF'),
    _Label.identity: _label(
      r'IDEN[TL]ITY\s*NUM[BH]ER|CNIC|N\.?I\.?C\.?|ID\s*NO(?:\.|MBER)?',
    ),
  };

  /// Long labels, for lines with one or two misread letters.
  static const Map<String, _Label> _labelTexts = {
    'FATHERNAME': _Label.father,
    'HUSBANDNAME': _Label.husband,
    'DATEOFBIRTH': _Label.dob,
    'DATEOFISSUE': _Label.issue,
    'DATEOFEXPIRY': _Label.expiry,
    'IDENTITYNUMBER': _Label.identity,
  };

  static RegExp _label(String words) =>
      RegExp('^(?:$words)(?![A-Z0-9])\\s*[:\\-]?\\s*(.*)\$');

  static final Set<String> _noiseWords =
      ('ISLAMIC REPUBLIC OF PAKISTAN NATIONAL IDENTITY CARD NADRA GOVERNMENT '
              'HOLDER HOLDERS SIGNATURE SIGN DATE ISSUE EXPIRY EXPIRES VALID '
              'UNTIL THRU CNIC NIC UID COUNTRY STAY PERMANENT ADDRESS NUMBER '
              'PAKISTANI CITIZEN SMART CHIP MACHINE READABLE ZONE BARCODE QR '
              'CODE DOCUMENT GENDER SEX BIRTH NAME FATHER HUSBAND')
          .split(' ')
          .toSet();

  /// Parses plain lines (no positions): a value follows its label.
  OcrResult parse(List<String> rawLines) => parseDocument(
        RecognizedOcrDocument(
          rawLines: rawLines,
          normalizedLines: rawLines,
          blocks: const [],
          rawText: rawLines.join('\n'),
          normalizedText: rawLines.join('\n'),
        ),
      );

  OcrResult parseDocument(RecognizedOcrDocument document) {
    final lines = [
      for (final line in document.linesForParsing)
        if (line.text.trim().isNotEmpty) _Line.of(line),
    ];
    final dates = _dates(lines);

    final result = OcrResult(
      name: _name(lines, _Label.name) ?? _nameAboveParent(lines),
      fatherName: _name(lines, _Label.father),
      husbandName: _name(lines, _Label.husband),
      cnic: _cnic(lines),
      dateOfBirth: _format(dates.dob),
      gender: _gender(lines),
      issueDate: _format(dates.issue),
      expiryDate: _format(dates.expiry),
      rawText: document.rawLines,
      normalizedText: document.normalizedLines,
    );
    OcrDebugLogger.logParseTrace(
      regexMatches: const [],
      rejectedCandidates: const [],
      result: result,
    );
    return result;
  }

  // --- Labels -------------------------------------------------------------

  static ({_Label label, String inline})? _findLabel(String raw, String upper) {
    for (final entry in _labelPatterns.entries) {
      final match = entry.value.firstMatch(upper);
      if (match == null) continue;
      final inline = match.group(1)!;
      // Same length in both forms, so the original letter case is kept.
      return (
        label: entry.key,
        inline: raw.substring(raw.length - inline.length).trim(),
      );
    }

    final letters = upper.replaceAll(RegExp('[^A-Z0-9]'), '');
    for (final entry in _labelTexts.entries) {
      if ((letters.length - entry.key.length).abs() <= 2 &&
          _distance(letters, entry.key) <= 2) {
        return (label: entry.value, inline: '');
      }
    }
    return null;
  }

  static int _distance(String a, String b) {
    var row = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final next = List<int>.filled(b.length + 1, i);
      for (var j = 1; j <= b.length; j++) {
        next[j] = math.min(
          math.min(next[j - 1], row[j]) + 1,
          row[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1),
        );
      }
      row = next;
    }
    return row.last;
  }

  /// The line holding the value of label [index]: the nearest acceptable text
  /// below it in the same column, otherwise the nearest one to its right.
  _Line? _valueNear(
    List<_Line> lines,
    int index,
    bool Function(_Line line) accepts,
  ) {
    final label = lines[index].box;
    if (label == null) {
      if (index + 1 >= lines.length) return null;
      final next = lines[index + 1];
      return next.label == null && accepts(next) ? next : null;
    }

    _Line? below;
    _Line? right;
    for (final line in lines) {
      final box = line.box;
      if (box == null || identical(line, lines[index])) continue;
      // Another label ends the search: what follows it belongs to it.
      if (line.label == null && !accepts(line)) continue;

      final isBelow = box.centerY > label.bottom &&
          box.top <= label.bottom + label.height * 2 &&
          (box.left - label.left).abs() <=
              math.max(label.height * 2, label.width * 0.6);
      if (isBelow) {
        if (below == null || box.centerY < below.box!.centerY) below = line;
        continue;
      }

      final isRight = (box.centerY - label.centerY).abs() <=
              math.max(label.height, box.height) * 0.7 &&
          box.left >= label.right - label.height * 0.5;
      if (isRight && (right == null || box.left < right.box!.left)) {
        right = line;
      }
    }
    if (below != null && below.label == null) return below;
    return right?.label == null ? right : null;
  }

  // --- CNIC number --------------------------------------------------------

  String? _cnic(List<_Line> lines) {
    // Single lines first, then a number broken over neighbouring pieces.
    for (final size in const [1, 2, 3]) {
      for (var i = 0; i + size <= lines.length; i++) {
        final found = _matchCnic(
          lines.sublist(i, i + size).map((l) => l.text).join(' '),
        );
        if (found != null) return found;
      }
    }
    return null;
  }

  static String? _matchCnic(String upper) {
    // Dates are taken out first: their digits must never form a CNIC number.
    final text = upper.replaceAll(_datePattern, ' # ');

    String? check(String candidate) {
      final compact = candidate.replaceAll(RegExp('[^0-9A-Z]'), '');
      // Mostly real digits, so ordinary words are never read as a number.
      if (compact.replaceAll(RegExp('[^0-9]'), '').length < 10) return null;
      final digits = _toDigits(compact);
      if (!RegExp(r'^[1-8]\d{12}$').hasMatch(digits)) return null;
      return '${digits.substring(0, 5)}-${digits.substring(5, 12)}-'
          '${digits.substring(12)}';
    }

    for (final match in _cnicPattern.allMatches(text)) {
      final found = check(match.group(0)!);
      if (found != null) return found;
    }

    var run = '';
    for (final token in [...text.split(RegExp(r'\s+')), '#']) {
      if (_digitToken.hasMatch(token)) {
        run += token;
      } else {
        final found = check(run);
        if (found != null) return found;
        run = '';
      }
    }
    return null;
  }

  static String _toDigits(String upper) =>
      upper.split('').map((c) => _digitFor[c] ?? c).join();

  // --- Names --------------------------------------------------------------

  String? _name(List<_Line> lines, _Label label) {
    for (var i = 0; i < lines.length; i++) {
      if (lines[i].label != label) continue;

      final inline = _cleanName(lines[i].inline);
      final labelBox = lines[i].box;
      if (labelBox == null) {
        final name = _nameFromFollowing(lines, i, inline);
        if (name != null) return name;
        continue;
      }
      if (inline != null) return _collapseRepeat(inline);

      final value = _valueNear(lines, i, _isName);
      if (value == null) continue;
      final parts = [_cleanName(value.raw)!];
      final second = _wrappedLine(lines, value.box!);
      if (second != null) parts.add(_cleanName(second.raw)!);
      return _collapseRepeat(parts.join(' '));
    }
    return null;
  }

  /// The second line of a long name: right below the first one, starting at
  /// the same place and printed in the same size.
  _Line? _wrappedLine(List<_Line> lines, OcrBoundingBox first) {
    for (final line in lines) {
      final box = line.box;
      if (box == null || line.label != null || !_isName(line)) continue;
      final ratio = box.height / first.height;
      if (box.centerY > first.bottom &&
          box.top - first.bottom <= first.height * 0.8 &&
          (box.left - first.left).abs() <= first.height &&
          ratio > 0.7 &&
          ratio < 1.4) {
        return line;
      }
    }
    return null;
  }

  /// Without positions: the lines after the label, up to the next field.
  String? _nameFromFollowing(List<_Line> lines, int index, String? inline) {
    var joined = inline ?? '';
    for (var i = index + 1; i < lines.length && i <= index + 4; i++) {
      final line = lines[i];
      if (line.label != null) break;
      // A piece starting in lower case continues the previous word.
      if (joined.isNotEmpty && RegExp(r'^[a-z]+$').hasMatch(line.raw)) {
        joined += line.raw;
        continue;
      }
      if (!_isName(line)) break;
      final part = _cleanName(line.raw)!;
      if (part.toUpperCase() == joined.toUpperCase()) continue;
      joined = joined.isEmpty ? part : '$joined $part';
    }
    return joined.isEmpty ? null : _collapseRepeat(joined);
  }

  /// When the "Name" label itself was missed: the name is the line above the
  /// father's / husband's label.
  String? _nameAboveParent(List<_Line> lines) {
    if (lines.any((line) => line.label == _Label.name)) return null;
    for (var i = 1; i < lines.length; i++) {
      final label = lines[i].label;
      if (label != _Label.father && label != _Label.husband) continue;
      final box = lines[i].box;
      for (var j = i - 1; j >= 0; j--) {
        final above = lines[j];
        if (above.label != null) return null;
        final aboveBox = above.box;
        if (box != null &&
            aboveBox != null &&
            ((aboveBox.left - box.left).abs() > box.height * 2 ||
                box.top - aboveBox.bottom > box.height * 2.5)) {
          continue;
        }
        return _isName(above) ? _collapseRepeat(_cleanName(above.raw)!) : null;
      }
    }
    return null;
  }

  static bool _isName(_Line line) =>
      _cleanName(line.raw) != null &&
      !_genderPattern.hasMatch(line.text) &&
      !_datePattern.hasMatch(line.text) &&
      _matchCnic(line.text) == null;

  /// The name in [raw] as printed, without scraps around it; null when it does
  /// not look like a name. Names on the card start with a capital letter, so
  /// loose lower-case pieces at the ends are misread Urdu or background.
  static String? _cleanName(String raw) {
    final words = <String>[];
    for (final token in raw.split(RegExp(r'[\s.,:]+'))) {
      var word = token.replaceAll(RegExp(r'^[^A-Za-z0-9]+|[^A-Za-z0-9]+$'), '');
      final digits = word.replaceAll(RegExp('[^0-9]'), '').length;
      if (digits > 0 && word.length - digits >= digits * 2) {
        word = word
            .replaceAll('0', 'o')
            .replaceAll('1', 'l')
            .replaceAll('5', 's')
            .replaceAll('8', 'B');
      }
      if (_nameWord.hasMatch(word)) words.add(word);
    }

    bool capital(String word) => RegExp('^[A-Z]').hasMatch(word);
    while (words.isNotEmpty && !capital(words.first)) {
      words.removeAt(0);
    }
    while (words.isNotEmpty && !capital(words.last)) {
      words.removeLast();
    }
    if (words.isEmpty) return null;
    if (words.length == 1 && words.single.length < 3) return null;

    final noise =
        words.where((w) => _noiseWords.contains(w.toUpperCase())).length;
    if (noise / words.length > 0.5) return null;

    return words.map(_wordCase).join(' ');
  }

  /// "KHAN" → "Khan"; "ur", "bin" and the like stay as printed.
  static String _wordCase(String word) => word.split('-').map((part) {
        if (part == part.toLowerCase()) return part;
        return part[0].toUpperCase() + part.substring(1).toLowerCase();
      }).join('-');

  /// "Ayesha Khan Ayesha Khan" → "Ayesha Khan"; "Khan Khan" is left alone.
  static String _collapseRepeat(String name) {
    final words = name.split(' ');
    if (words.length < 4 || words.length.isOdd) return name;
    final half = words.length ~/ 2;
    final first = words.sublist(0, half).join(' ');
    final second = words.sublist(half).join(' ');
    return first.toUpperCase() == second.toUpperCase() ? first : name;
  }

  // --- Dates --------------------------------------------------------------

  _Dates _dates(List<_Line> lines) {
    final all = <DateTime>{
      for (final line in lines) ..._datesIn(line.text),
    }.toList()
      ..sort();

    // Three dates on a CNIC can only be birth, issue and expiry, in that order.
    if (all.length == 3) {
      final ordered = _Dates(all[0], all[1], all[2]);
      if (ordered.plausible) return ordered;
    }

    DateTime? labeled(_Label label) {
      for (var i = 0; i < lines.length; i++) {
        if (lines[i].label != label) continue;
        final inline = _datesIn(lines[i].inline.toUpperCase());
        if (inline.length == 1) return inline.single;
        final value =
            _valueNear(lines, i, (line) => _datesIn(line.text).length == 1);
        if (value != null) return _datesIn(value.text).single;
      }
      return null;
    }

    final known = _Dates(
      labeled(_Label.dob),
      labeled(_Label.issue),
      labeled(_Label.expiry),
    );
    final rest = all.where((date) => !known.contains(date)).toList();
    if (!known.plausible || rest.isEmpty || rest.length > 3) return known;

    // Dates whose label was missed: accept only what every possible
    // arrangement agrees on.
    final options = <_Dates>[];
    void place(int index, _Dates current, int slot) {
      if (index == rest.length) {
        if (current.plausible) options.add(current);
        return;
      }
      for (var s = slot; s < 3; s++) {
        if (current[s] != null) continue;
        place(index + 1, current.put(s, rest[index]), s + 1);
      }
    }

    place(0, known, 0);
    if (options.isEmpty) return known;
    DateTime? agreed(int slot) =>
        options.every((o) => o[slot] == options.first[slot])
            ? options.first[slot]
            : null;
    return _Dates(agreed(0), agreed(1), agreed(2));
  }

  static List<DateTime> _datesIn(String upper) {
    final dates = <DateTime>[];
    for (final match in _datePattern.allMatches(upper)) {
      final parts = [for (var g = 1; g <= 3; g++) match.group(g)!];
      final joined = parts.join();
      if (joined.replaceAll(RegExp('[^0-9]'), '').length < joined.length - 2) {
        continue;
      }
      final day = int.parse(_toDigits(parts[0]));
      final month = int.parse(_toDigits(parts[1]));
      var year = int.parse(_toDigits(parts[2]));
      if (parts[2].length == 2) {
        // Up to 12 years ahead is an expiry date, otherwise the last century.
        year += year <= DateTime.now().year % 100 + 12 ? 2000 : 1900;
      }
      if (year < 1900 || year > 2100) continue;
      final date = DateTime.utc(year, month, day);
      // DateTime rolls 31 February over to March: such a date was misread.
      if (date.month == month && date.day == day) dates.add(date);
    }
    return dates;
  }

  static String? _format(DateTime? date) => date == null
      ? null
      : '${date.day.toString().padLeft(2, '0')}.'
          '${date.month.toString().padLeft(2, '0')}.${date.year}';

  /// Whether the dates (dd.mm.yyyy, empty = unknown) can belong to one card.
  static bool datesPlausible({
    required String dob,
    required String issue,
    required String expiry,
  }) {
    DateTime? read(String value) => _datesIn(value).firstOrNull;
    return _Dates(read(dob), read(issue), read(expiry)).plausible;
  }

  // --- Gender -------------------------------------------------------------

  String? _gender(List<_Line> lines) {
    String? read(String text) {
      final upper = text.toUpperCase();
      return switch (_genderPattern.firstMatch(upper)?.group(1)) {
        'M' || 'MALE' => 'Male',
        'F' || 'FEMALE' => 'Female',
        'X' => 'X',
        _ => null,
      };
    }

    for (var i = 0; i < lines.length; i++) {
      if (lines[i].label != _Label.gender) continue;
      final inline = read(lines[i].inline);
      if (inline != null) return inline;
      final value = _valueNear(lines, i, (line) => read(line.text) != null);
      if (value != null) return read(value.text);
    }
    for (final line in lines) {
      if (RegExp(r'^(MALE|FEMALE|M|F)$').hasMatch(line.text)) {
        return read(line.text);
      }
    }
    return null;
  }
}

class _Line {
  const _Line(this.raw, this.text, this.box, this.label, this.inline);

  factory _Line.of(OcrTextLine line) {
    final raw = line.text
        .replaceAll(RegExp('[—–]'), '-')
        .replaceAll(RegExp('[’‘`´]'), "'")
        .replaceAll('|', ' ')
        // Letters outside English could change length in upper case.
        .replaceAll(RegExp(r'[^\x20-\x7E]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final upper = raw.toUpperCase();
    final found = CnicParser._findLabel(raw, upper);
    return _Line(
      raw,
      upper,
      line.boundingBox,
      found?.label,
      found?.inline ?? '',
    );
  }

  final String raw;

  /// [raw] in upper case.
  final String text;
  final OcrBoundingBox? box;
  final _Label? label;

  /// What follows the label on the same line.
  final String inline;
}

class _Dates {
  const _Dates(this.dob, this.issue, this.expiry);

  final DateTime? dob;
  final DateTime? issue;
  final DateTime? expiry;

  DateTime? operator [](int slot) => [dob, issue, expiry][slot];

  _Dates put(int slot, DateTime date) => _Dates(
        slot == 0 ? date : dob,
        slot == 1 ? date : issue,
        slot == 2 ? date : expiry,
      );

  bool contains(DateTime date) =>
      date == dob || date == issue || date == expiry;

  /// Cards are issued to people over 10 and stay valid for years.
  bool get plausible {
    final now = DateTime.now();
    double years(DateTime a, DateTime b) => b.difference(a).inDays / 365.25;
    final dob = this.dob;
    final issue = this.issue;
    final expiry = this.expiry;
    if (dob != null && years(dob, now) < 15) return false;
    if (issue != null && issue.isAfter(now.add(const Duration(days: 1)))) {
      return false;
    }
    if (dob != null && issue != null && years(dob, issue) < 10) return false;
    if (dob != null && expiry != null && years(dob, expiry) < 15) return false;
    if (issue != null && expiry != null) {
      final validity = years(issue, expiry);
      if (validity < 0.9 || validity > 20) return false;
    }
    return true;
  }
}
