import 'package:flutter/material.dart';
import 'package:gbserp/core/presentation/smart/detail/count_up_text.dart';
import 'package:gbserp/core/presentation/smart/detail/detail_amount_tap.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';

/// One figure in a [DetailHeroBreakdown]: "Subtotal ৳…", a [value] on its own such as "3 lines",
/// or a worded [DetailHeroFigure.phrase] such as "6 sale orders".
class DetailHeroFigure {
  final String? label;
  final String value;

  /// For a [DetailHeroFigure.phrase], the part of [value] in white — usually its count.
  final String? emphasis;

  /// Set by [DetailHeroFigure.phrase]: [value] reads in the softer label colour rather than white.
  final bool isPhrase;

  /// The [value] as a number, with [fullFormat]: a tap on a figure written short (৳ 2.21 L) then
  /// shows it in full. Either null leaves the figure as it is.
  final double? amount;
  final String Function(double amount)? fullFormat;

  const DetailHeroFigure({this.label, required this.value, this.amount, this.fullFormat})
    : emphasis = null,
      isPhrase = false;

  /// A worded figure in the softer label colour with only its [emphasis] in white: "6 sale orders".
  /// Without one, or when the wording does not contain it, the whole phrase is soft.
  const DetailHeroFigure.phrase(this.value, {this.emphasis})
    : label = null,
      isPhrase = true,
      amount = null,
      fullFormat = null;
}

/// The figures behind a v2 detail header's amount — "Subtotal ৳… · Discounts − ৳… · 3 lines" —
/// the values in white on the softer label colour, wrapping as needed.
class DetailHeroBreakdown extends StatelessWidget {
  final List<DetailHeroFigure> figures;

  /// The softer colour the labels and phrases read in; null for the header's usual
  /// [AppColors.brand100]. A header on another gradient, such as the red one, passes its own.
  final Color? labelColor;

  const DetailHeroBreakdown({super.key, required this.figures, this.labelColor});

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.labelSmall?.copyWith(color: labelColor ?? AppColors.brand100);
    const strong = TextStyle(color: AppColors.fgInverse);

    Widget phrase(DetailHeroFigure figure) {
      final text = figure.value;
      final emphasis = figure.emphasis ?? '';
      final at = emphasis.isEmpty ? -1 : text.indexOf(emphasis);
      if (at < 0) return Text(text, style: base);
      return Text.rich(
        TextSpan(
          style: base,
          children: [
            TextSpan(text: text.substring(0, at)),
            TextSpan(text: emphasis, style: strong),
            TextSpan(text: text.substring(at + emphasis.length)),
          ],
        ),
      );
    }

    Widget text(DetailHeroFigure figure) {
      if (figure.isPhrase) return phrase(figure);
      final label = figure.label;
      if (label == null) return CountUpText(figure.value, builder: (v) => Text(v, style: base?.merge(strong)));
      return CountUpText(
        figure.value,
        builder: (v) => Text.rich(
          TextSpan(
            style: base,
            children: [
              TextSpan(text: '$label '),
              TextSpan(text: v, style: strong),
            ],
          ),
        ),
      );
    }

    Widget figure(DetailHeroFigure figure) => DetailAmountTap(
      amount: figure.amount,
      fullFormat: figure.fullFormat,
      shown: figure.value,
      label: figure.label,
      child: text(figure),
    );

    return Wrap(
      spacing: UISpace.space2Half,
      runSpacing: UISpace.space0,
      children: [
        for (var i = 0; i < figures.length; i++) ...[
          if (i > 0) Text('·', style: base),
          figure(figures[i]),
        ],
      ],
    );
  }
}
