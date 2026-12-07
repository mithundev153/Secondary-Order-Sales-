import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_entrance.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_header.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// The page a role dashboard is built on: its [header] sliver, the [hero] card sitting on the
/// header's gradient, and the [cards] under it, with pull to refresh.
///
/// The cards are built as they scroll into view, so their numbers count up where they can be
/// seen; once built they stay alive and don't replay on every pass.
class DashboardScrollView extends StatelessWidget {
  /// Usually a [DashboardHeader] built with [headerLayout].
  final Widget header;
  final DashboardHeaderLayout headerLayout;

  /// The card on the header gradient; without it the gradient's band still holds its place.
  final Widget? hero;
  final Key? heroKey;

  /// Each card with an id, so it keeps its identity (and its finished animation) when another
  /// card appears or disappears above it.
  final List<(String, Widget)> cards;

  /// A new key gives a fresh list, built lazily again so its cards animate in view — e.g. when
  /// the period changes.
  final Key? cardsKey;
  final RefreshCallback onRefresh;

  const DashboardScrollView({
    super.key,
    required this.header,
    required this.headerLayout,
    this.hero,
    this.heroKey,
    required this.cards,
    this.cardsKey,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final heroCard = hero;

    return ColoredBox(
      color: AppColors.bg,
      child: RefreshIndicator(
        onRefresh: onRefresh,
        color: AppColors.primary,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            header,
            SliverToBoxAdapter(
              child: Stack(
                children: [
                  Positioned(top: 0, left: 0, right: 0, child: DashboardHeaderBand(layout: headerLayout)),
                  if (heroCard == null)
                    SizedBox(height: headerLayout.overlap)
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM),
                      child: _AnimatedCard(key: heroKey, index: 0, child: heroCard),
                    ),
                ],
              ),
            ),
            SliverPadding(
              key: cardsKey,
              // The bottom inset clears a floating navigation bar the body extends behind.
              padding: EdgeInsets.fromLTRB(
                UISpace.paddingM,
                UISpace.space3,
                UISpace.paddingM,
                MediaQuery.paddingOf(context).bottom + UISpace.space6,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  [
                    for (final (i, (id, card)) in cards.indexed)
                      KeepAlive(
                        key: ValueKey(id),
                        keepAlive: true,
                        child: RepaintBoundary(
                          child: Padding(
                            padding: EdgeInsets.only(top: i > 0 ? UISpace.space3 : 0),
                            child: _AnimatedCard(index: i + 1, child: card),
                          ),
                        ),
                      ),
                  ],
                  addAutomaticKeepAlives: false,
                  addRepaintBoundaries: false,
                  addSemanticIndexes: false,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A card's entrance; only the first screenful cascades, later cards enter without a wait.
class _AnimatedCard extends StatelessWidget {
  final int index;
  final Widget child;

  const _AnimatedCard({super.key, required this.index, required this.child});

  static const int _maxStagger = 2;

  @override
  Widget build(BuildContext context) => DashboardEntrance(index: index.clamp(0, _maxStagger), child: child);
}
