import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:secondary_sales/core/presentation/smart/dashboard/dashboard_entrance.dart';
import 'package:secondary_sales/core/presentation/smart/detail/detail_hero.dart';
import 'package:secondary_sales/core/presentation/smart/detail/detail_hero_bar.dart';
import 'package:secondary_sales/core/presentation/smart/others/lifted_box.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/responsive_breakpoints.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// The measurements a [DetailHeroScaffold] hands its bar and hero, worked out from the screen width.
class DetailHeroLayout {
  /// The side margin: tighter on a small phone.
  final double gutter;

  /// Width the content is capped at on wide screens; the gradient still spans the screen.
  final double maxContentWidth;

  /// How far the first card reaches up into the hero.
  final double overlap;

  const DetailHeroLayout({required this.gutter, required this.maxContentWidth, required this.overlap});
}

/// A v2 detail or review page: the [DetailHeroBar] pinned at the top, the [DetailHero] under it, the
/// [cards] — the first one sitting on the hero's gradient — and an optional [footer] pinned to the
/// bottom.
///
/// Back, the title and the bar's action stay pinned; the rest of the hero and the cards scroll under
/// them. Each card fades in after the one above it, and a card with a key keeps its entrance when
/// another arrives above it.
class DetailHeroScaffold extends StatelessWidget {
  /// A [DetailHeroBar], or a widget building one.
  final Widget Function(DetailHeroLayout layout) bar;

  /// A [DetailHero], or a widget building one, given the same [DetailHeroLayout.overlap].
  final Widget Function(DetailHeroLayout layout) hero;
  final List<Widget> cards;
  final Widget? footer;

  /// Keys the [Scaffold], so tests can find the screen.
  final Key? scaffoldKey;

  /// Pull to refresh, the spinner dropping in under the bar. Null leaves it out.
  final RefreshCallback? onRefresh;

  /// Keys the pull to refresh, so a button can run it, spinner included.
  final GlobalKey<RefreshIndicatorState>? refreshKey;

  const DetailHeroScaffold({
    super.key,
    required this.bar,
    required this.hero,
    required this.cards,
    this.footer,
    this.scaffoldKey,
    this.onRefresh,
    this.refreshKey,
  });

  /// How far the first card reaches up into the hero.
  static const double cardOverlap = UISpace.space12;

  @override
  Widget build(BuildContext context) {
    // The header is dark, so the status bar icons go light.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: AppColors.bg,
        bottomNavigationBar: footer,
        // A [footer] clears the system navigation bar itself, and the Scaffold then drops the inset
        // from the body. Without one, the page stops above the bar so nothing scrolls behind it;
        // the hero still runs up under the status bar.
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final layout = DetailHeroLayout(
                gutter: ResponsiveBreakpoints.isSmallPhone(constraints.maxWidth) ? UISpace.space3 : UISpace.paddingM,
                maxContentWidth: ResponsiveBreakpoints.isTablet(constraints.maxWidth)
                    ? ResponsiveBreakpoints.maxContentWidth
                    : double.infinity,
                overlap: cardOverlap,
              );
              final gutter = layout.gutter;
              final refresh = onRefresh;

              final scrollView = CustomScrollView(
                // A short page still has to scroll for the pull to register.
                physics: refresh == null ? null : const AlwaysScrollableScrollPhysics(),
                slivers: [
                  bar(layout),
                  // One sliver, so the lifted cards paint over the hero rather than under it.
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LiftedBox(lift: DetailHeroBar.extentOf(context), child: hero(layout)),
                        LiftedBox(
                          lift: cardOverlap,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(gutter, 0, gutter, UISpace.space6),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: layout.maxContentWidth),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    for (var i = 0; i < cards.length; i++) ...[
                                      if (i > 0) const SizedBox(height: UISpace.space3),
                                      DashboardEntrance(
                                        key: switch (cards[i].key) {
                                          final key? => ValueKey(key),
                                          null => null,
                                        },
                                        index: i,
                                        child: cards[i],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
              if (refresh == null) return scrollView;

              return RefreshIndicator(
                key: refreshKey,
                edgeOffset: DetailHeroBar.extentOf(context),
                onRefresh: refresh,
                child: scrollView,
              );
            },
          ),
        ),
      ),
    );
  }
}
