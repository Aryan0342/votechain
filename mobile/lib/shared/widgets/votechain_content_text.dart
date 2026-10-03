import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_typography.dart';

/// True when [text] contains Arabic-script (Urdu) letters.
bool hasUrduScript(String text) => RegExp(r'[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿]').hasMatch(text);

/// The style for text that comes from the data (a name, an election title).
///
/// On an Urdu screen such text is often English. The Urdu theme gives every
/// line the tall Nastaliq line height and font, which makes an English name look
/// loose and uses a serif fallback face. So when the text has no Arabic-script
/// letters it is set in the normal Latin face with normal line spacing; Urdu
/// text keeps the style it was given.
TextStyle? contentStyle(BuildContext context, String text, TextStyle? style) {
  if (style == null) return null;
  final urdu = AppTypography.isUrdu(Localizations.localeOf(context));
  if (!urdu || hasUrduScript(text)) return style;

  return GoogleFonts.inter(
    textStyle: style.copyWith(
      fontSize: (style.fontSize ?? 14) / 1.1,
      height: 1.35,
      letterSpacing: 0,
    ),
  );
}

/// [Text] for data text; see [contentStyle].
class ContentText extends StatelessWidget {
  const ContentText(
    this.data, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  final String data;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      data,
      textDirection: hasUrduScript(data) ? null : TextDirection.ltr,
      style: contentStyle(context, data, style),
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
    );
  }
}
