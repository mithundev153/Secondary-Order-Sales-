import 'package:flutter/material.dart';

/// Turns lightly-marked-up translated strings into styled [TextSpan]s.
///
/// Lets a single ARB entry carry its own emphasis:
///
/// ```json
/// "savingsBannerMessage": "You're saving <b>{amount}</b> on this order"
/// ```
///
/// The point is that translators control both where the emphasis sits *and*
/// how far it reaches — a language that wants the amount and its noun bold
/// together can write `<b>{amount}</b>` or `<b>{amount} সাশ্রয়</b>` without the
/// widget changing.
///
/// Only `<b>` is understood. This is not an HTML parser: there are no
/// attributes, no entities, and no nesting. Placeholder values are interpolated
/// before parsing, so never pass user-supplied text through a marked-up string
/// — a value containing `<b>` would be read as markup.
class TextMarkup {
  TextMarkup._();

  static final RegExp _bold = RegExp(r'<b>(.*?)</b>', dotAll: true);

  /// Any tag left over once the well-formed pairs are consumed — a translation
  /// with an unclosed `<b>` should lose its emphasis, never render the tag.
  static final RegExp _strayTag = RegExp(r'</?b>');

  /// Parses [markup] into spans, applying [boldStyle] to each `<b>` run.
  ///
  /// Untagged text yields a single plain span, so this is safe to call on any
  /// string whether or not it carries markup.
  static List<TextSpan> parse(String markup, {required TextStyle boldStyle}) {
    final spans = <TextSpan>[];
    var cursor = 0;

    void addPlain(String text) {
      final cleaned = text.replaceAll(_strayTag, '');
      if (cleaned.isNotEmpty) spans.add(TextSpan(text: cleaned));
    }

    for (final match in _bold.allMatches(markup)) {
      if (match.start > cursor) addPlain(markup.substring(cursor, match.start));

      final bold = match.group(1) ?? '';
      if (bold.isNotEmpty) spans.add(TextSpan(text: bold, style: boldStyle));

      cursor = match.end;
    }

    if (cursor < markup.length) addPlain(markup.substring(cursor));

    return spans;
  }
}
