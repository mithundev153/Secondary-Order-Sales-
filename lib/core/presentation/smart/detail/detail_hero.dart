import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_motion.dart';
import 'package:secondary_sales/core/presentation/smart/detail/detail_hero_amount.dart';
import 'package:secondary_sales/core/presentation/smart/detail/detail_hero_bar.dart';
import 'package:secondary_sales/core/presentation/smart/detail/detail_hero_breakdown.dart';
import 'package:secondary_sales/core/presentation/smart/detail/detail_hero_chip.dart';
import 'package:secondary_sales/core/presentation/smart/detail/detail_hero_gradient_painter.dart';
import 'package:secondary_sales/core/presentation/smart/detail/detail_hero_party_card.dart';
import 'package:secondary_sales/core/presentation/smart/image_widgets/brand_watermark.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// A v2 detail page's gradient header, top to bottom: status [chips], the [amount], the
/// [breakdown] behind it and the [party] the order is with, over a faint [BrandWatermark].
///
/// Its top [DetailHeroBar.extentOf] is left clear for the bar pinned over it — lift the hero by that
/// much with a `LiftedBox` so its gradient runs up behind the bar. The gradient also runs [overlap]
/// past the content so the first card below can sit on it — lift that card by the same amount.
/// [DetailHeroScaffold] does both.
class DetailHero extends StatelessWidget {
  /// Usually [DetailHeroChip]s. Empty leaves the row out.
  final List<Widget> chips;

  /// Set it to something that changes with the status, and a status that moves on — after an
  /// approval, say — fades over to the new chips. Null swaps them without a fade.
  final Key? chipsKey;

  /// Usually a [DetailHeroAmount].
  final Widget amount;

  /// Usually a [DetailHeroBreakdown].
  final Widget? breakdown;

  /// Usually a [DetailHeroPartyCard].
  final Widget? party;

  final double overlap;
  final double gutter;

  /// Width the content is capped at on wide screens; the gradient still spans the screen.
  final double maxContentWidth;
  final DetailHeroGradientPainter painter;

  const DetailHero({
    super.key,
    this.chips = const [],
    this.chipsKey,
    required this.amount,
    this.breakdown,
    this.party,
    required this.overlap,
    required this.gutter,
    this.maxContentWidth = double.infinity,
    this.painter = const DetailHeroGradientPainter(),
  });

  @override
  Widget build(BuildContext context) {
    final details = breakdown;
    final partyCard = party;

    return CustomPaint(
      painter: painter,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          // Behind the content, and sized by it: the hero lays out as it would without it.
          const Positioned.fill(child: BrandWatermark.header()),
          Padding(
            padding: EdgeInsets.fromLTRB(gutter, DetailHeroBar.extentOf(context), gutter, overlap + UISpace.space4),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (chips.isNotEmpty) ...[
                      const SizedBox(height: UISpace.space1Half),
                      _chips(context),
                    ],
                    const SizedBox(height: UISpace.space3Half),
                    amount,
                    if (details != null) ...[const SizedBox(height: UISpace.space1), details],
                    if (partyCard != null) ...[const SizedBox(height: UISpace.space4), partyCard],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chips(BuildContext context) {
    final key = chipsKey;
    final row = Wrap(key: key, spacing: UISpace.space1Half, runSpacing: UISpace.space1Half, children: chips);
    if (key == null) return row;

    return AnimatedSwitcher(
      duration: DashboardMotion.of(context, DashboardMotion.quick),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topLeft,
        children: [...previous, ?current],
      ),
      child: row,
    );
  }
}
