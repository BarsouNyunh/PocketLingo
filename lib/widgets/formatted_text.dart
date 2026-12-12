import 'package:flutter/material.dart';

/// A widget that renders inline formatting like <u>underlined</u>, <b>bold</b>, and <i>italic</i> tags
/// as visual TextSpans instead of plain raw strings.
class FormattedText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const FormattedText(
    this.text, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    if (!text.contains('<')) {
      return Text(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final spans = parseFormattedTextSpans(text, baseStyle: style);
    return Text.rich(
      TextSpan(style: style, children: spans),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  static List<InlineSpan> parseFormattedTextSpans(
    String text, {
    TextStyle? baseStyle,
  }) {
    if (!text.contains('<')) {
      return [TextSpan(text: text, style: baseStyle)];
    }

    final List<InlineSpan> spans = [];
    final RegExp tagExp = RegExp(r'<(/?)([a-z1-6]+)>', caseSensitive: false);

    int lastIndex = 0;
    bool isUnderlined = false;
    bool isBold = false;
    bool isItalic = false;

    for (final Match match in tagExp.allMatches(text)) {
      if (match.start > lastIndex) {
        final content = text.substring(lastIndex, match.start);
        spans.add(TextSpan(
          text: content,
          style: TextStyle(
            decoration: isUnderlined ? TextDecoration.underline : TextDecoration.none,
            fontWeight: isBold ? FontWeight.bold : null,
            fontStyle: isItalic ? FontStyle.italic : null,
          ),
        ));
      }

      final isClosing = match.group(1) == '/';
      final tagName = match.group(2)!.toLowerCase();

      if (tagName == 'u') {
        isUnderlined = !isClosing;
      } else if (tagName == 'b') {
        isBold = !isClosing;
      } else if (tagName == 'i') {
        isItalic = !isClosing;
      }

      lastIndex = match.end;
    }

    if (lastIndex < text.length) {
      final content = text.substring(lastIndex);
      spans.add(TextSpan(
        text: content,
        style: TextStyle(
          decoration: isUnderlined ? TextDecoration.underline : TextDecoration.none,
          fontWeight: isBold ? FontWeight.bold : null,
          fontStyle: isItalic ? FontStyle.italic : null,
        ),
      ));
    }

    return spans;
  }
}
