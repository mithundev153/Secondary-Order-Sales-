import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/card/app_card_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// Below this available width, cells stack one-per-row instead of two side
/// by side — keeps long values (e.g. formatted dates) from being squeezed
/// on small phones.
const double _twoColumnMinWidth = 280;

/// One cell of a [ReviewInfoGridWidget].
///
/// [value] and [label] arrive already formatted and localized — the grid is
/// pure layout, so each role's review screen decides how its own date format
/// and captions read.
class ReviewInfoIGridItem {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  /// Tints the value where the figure itself carries meaning — a credit shown
  /// in green, a deduction in amber. Left null, the value takes the default
  /// text colour.
  final Color? valueColor;

  const ReviewInfoIGridItem({
    required this.icon,
    required this.value,
    required this.label,
    this.iconColor = AppColors.primary,
    this.valueColor,
  });
}

/// The summary cells under the outlet/vendor card on an order review screen —
/// two per row, stacking on narrow phones.
///
/// Takes an arbitrary list rather than fixed fields so the secondary-sales and
/// primary-sales screens can each show the facts they actually have.
class ReviewInfoGridWidget extends StatelessWidget {
  final List<ReviewInfoIGridItem> items;

  const ReviewInfoGridWidget({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return AppCardWidget(
      backgroundColor: AppColors.bgMuted,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: UIRadius.md,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cells = [for (final item in items) _InfoCell(item: item)];

            if (constraints.maxWidth < _twoColumnMinWidth) {
              return Column(
                children: [
                  for (int i = 0; i < cells.length; i++) ...[
                    if (i > 0) const SizedBox(height: UISpace.space3),
                    cells[i],
                  ],
                ],
              );
            }

            return Column(
              children: [
                for (int i = 0; i < cells.length; i += 2) ...[
                  if (i > 0) const SizedBox(height: 2),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: cells[i]),
                        const SizedBox(width: 2),
                        // A trailing odd cell keeps its column rather than
                        // stretching across both.
                        Expanded(child: i + 1 < cells.length ? cells[i + 1] : const SizedBox.shrink()),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _InfoCell extends StatelessWidget {
  final ReviewInfoIGridItem item;

  const _InfoCell({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: UISpace.space3,
        vertical: UISpace.space3,
      ),
      color: AppColors.bgDefault,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -4,
            top: 0,
            bottom: 0,
            child: Icon(
              item.icon,
              size: UISpace.iconM,
              color: item.iconColor.withValues(alpha: 0.2),
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Label(
                item.value,
                color: item.valueColor,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Caption(
                item.label,
                color: AppColors.fgMuted,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
