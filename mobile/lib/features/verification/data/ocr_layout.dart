import 'dart:math' as math;

import 'recognized_ocr_document.dart';

/// One recognized word with its four corners (clockwise from the top left of
/// the text), in photo coordinates.
class OcrRawWord {
  const OcrRawWord(this.text, this.corners);

  final String text;
  final List<math.Point<double>> corners;
}

/// Turns the recognizer's lines into straight, separate, ordered pieces.
///
/// - A tilted or sideways card is straightened, so "below the label" really
///   means below it.
/// - Text printed far apart on one row is split: the two columns of a CNIC, and
///   the Urdu name printed to the right of the English one.
/// - The pieces are put in reading order, row by row.
List<OcrTextLine> layoutOcrLines(List<List<OcrRawWord>> rawLines) {
  final lines = [
    for (final line in rawLines)
      [
        for (final word in line)
          if (word.text.trim().isNotEmpty && word.corners.length == 4) word,
      ],
  ]..removeWhere((line) => line.isEmpty);
  if (lines.isEmpty) return const [];

  // Text direction of the whole card; long lines count more.
  var dx = 0.0;
  var dy = 0.0;
  for (final line in lines) {
    dx += line.last.corners[1].x - line.first.corners[0].x;
    dy += line.last.corners[1].y - line.first.corners[0].y;
  }
  final angle = math.atan2(dy, dx);
  final cos = math.cos(-angle);
  final sin = math.sin(-angle);

  OcrBoundingBox straighten(OcrRawWord word) {
    final xs = word.corners.map((p) => p.x * cos - p.y * sin);
    final ys = word.corners.map((p) => p.x * sin + p.y * cos);
    final left = xs.reduce(math.min);
    final top = ys.reduce(math.min);
    return OcrBoundingBox(
      left: left,
      top: top,
      width: xs.reduce(math.max) - left,
      height: ys.reduce(math.max) - top,
    );
  }

  final pieces = <OcrTextLine>[];
  for (final line in lines) {
    final words = [
      for (final word in line)
        OcrTextElement(text: word.text.trim(), boundingBox: straighten(word)),
    ]..sort((a, b) => a.boundingBox!.left.compareTo(b.boundingBox!.left));

    var current = <OcrTextElement>[];
    for (final word in words) {
      if (current.isNotEmpty) {
        final previous = current.last.boundingBox!;
        final box = word.boundingBox!;
        final gap = box.left - previous.right;
        if (gap > math.max(previous.height, box.height) * 1.2) {
          pieces.add(_join(current));
          current = [];
        }
      }
      current.add(word);
    }
    pieces.add(_join(current));
  }

  pieces.sort(
    (a, b) => a.boundingBox!.centerY.compareTo(b.boundingBox!.centerY),
  );
  final ordered = <OcrTextLine>[];
  var row = <OcrTextLine>[];
  void closeRow() {
    row.sort((a, b) => a.boundingBox!.left.compareTo(b.boundingBox!.left));
    ordered.addAll(row);
    row = [];
  }

  for (final piece in pieces) {
    if (row.isNotEmpty) {
      final first = row.first.boundingBox!;
      final box = piece.boundingBox!;
      if (box.centerY - first.centerY >
          math.min(first.height, box.height) * 0.6) {
        closeRow();
      }
    }
    row.add(piece);
  }
  closeRow();
  return List.unmodifiable(ordered);
}

OcrTextLine _join(List<OcrTextElement> words) {
  final boxes = words.map((w) => w.boundingBox!);
  final left = boxes.map((b) => b.left).reduce(math.min);
  final top = boxes.map((b) => b.top).reduce(math.min);
  return OcrTextLine(
    text: words.map((w) => w.text).join(' '),
    boundingBox: OcrBoundingBox(
      left: left,
      top: top,
      width: boxes.map((b) => b.right).reduce(math.max) - left,
      height: boxes.map((b) => b.bottom).reduce(math.max) - top,
    ),
    elements: List.unmodifiable(words),
  );
}
