import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/badges/app_badge_widget.dart';
import 'package:secondary_sales/core/presentation/smart/card/app_card_widget.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// One order in a list — a tinted leading icon, what the order is and who it
/// belongs to, its status, and what it comes to:
///
///     [icon]  Badda Outlet - 01            [Confirmed]
///             SO: Faisal Dealer
///             #...00138 • [3 items]    ৳1,960.00  ›
///
/// Takes plain values rather than an order entity, so every feature can render
/// its own order type through the same card.
///
/// Two shapes of it:
/// * the default constructor draws its own [AppCardWidget] chrome, for a list
///   of standalone cards;
/// * [OrderListCardWidget.row] drops the chrome, for a row inside a card that
///   already has it — e.g. a market group's expansion tile.
class OrderListCardWidget extends StatelessWidget {
  /// Headline — the outlet, or the order number where that is what identifies
  /// the row.
  final String title;

  /// Sits under [title] — e.g. the sales officer the order is booked under.
  final String? subtitle;

  /// Opens the bottom row — an order number, a date.
  final String? metaText;

  /// Chip on the bottom row, e.g. "3 items".
  final String? countLabel;

  /// Closes the bottom row, already formatted with its currency symbol.
  final String? amountText;

  final String? statusLabel;
  final Color? statusColor;
  final Color? statusBorderColor;
  final IconData? statusIcon;

  final IconData leadingIcon;
  final Color leadingColor;

  final bool showChevron;
  final VoidCallback? onTap;

  /// Corner radius when this card is one of a grouped stack — border and
  /// shadow are dropped so the stack reads as a single card. Ignored by
  /// [OrderListCardWidget.row], which draws no chrome anyway.
  final BorderRadius? groupedRadius;

  /// Whether to render bare, for a row inside a card that has chrome already.
  final bool _isBare;

  const OrderListCardWidget({
    super.key,
    required this.title,
    this.subtitle,
    this.metaText,
    this.countLabel,
    this.amountText,
    this.statusLabel,
    this.statusColor,
    this.statusBorderColor,
    this.statusIcon,
    this.leadingIcon = Icons.storefront_outlined,
    this.leadingColor = AppColors.success,
    this.showChevron = true,
    this.onTap,
    this.groupedRadius,
  }) : _isBare = false;

  const OrderListCardWidget.row({
    super.key,
    required this.title,
    this.subtitle,
    this.metaText,
    this.countLabel,
    this.amountText,
    this.statusLabel,
    this.statusColor,
    this.statusBorderColor,
    this.statusIcon,
    this.leadingIcon = Icons.storefront_outlined,
    this.leadingColor = AppColors.success,
    this.showChevron = true,
    this.onTap,
  }) : groupedRadius = null,
       _isBare = true;

  @override
  Widget build(BuildContext context) {
    if (_isBare) {
      return InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM, vertical: UISpace.space3),
          child: _content(),
        ),
      );
    }

    final isGrouped = groupedRadius != null;

    return AppCardWidget(
      hasBorder: !isGrouped,
      borderRadius: groupedRadius,
      boxShadow: isGrouped ? const [] : null,
      onTap: onTap,
      //padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM, vertical: UISpace.paddingS),
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space2),
      child: _content(),
    );
  }

  Widget _content() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(UISpace.space2),
          decoration: BoxDecoration(
            borderRadius: UIRadius.md,
            color: leadingColor.withValues(alpha: 0.08),
          ),
          child: Icon(leadingIcon, color: leadingColor, size: UISpace.iconS),
        ),

        const SizedBox(width: UISpace.space3),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _titleRow(),
              SizedBox(height: UISpace.space1),
              ..._metaRow(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _titleRow() {
    final subtitleText = subtitle ?? '';
    final status = statusLabel ?? '';
    final color = statusColor ?? AppColors.fgMuted;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LabelBold(title, maxLines: 1, overflow: TextOverflow.ellipsis),

              if (subtitleText.isNotEmpty)
                Caption(
                  subtitleText,
                  maxLines: 1,
                  color: AppColors.fgMuted,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),

        if (status.isNotEmpty) ...[
          const SizedBox(width: UISpace.space2),
          AppBadgeWidget(
            text: status,
            // prefixIcon: statusIcon,
            backgroundColor: color.withValues(alpha: 0.10),
            textColor: color,
            borderColor: statusBorderColor ?? color.withValues(alpha: 0.3),
            radius: UIRadius.radiusPill,
            isSmall: true,
          ),
        ],
      ],
    );
  }

  /// The bottom row, or nothing at all when there is none of it to show.
  List<Widget> _metaRow() {
    final meta = metaText ?? '';
    final count = countLabel ?? '';
    final amount = amountText ?? '';

    final hasTrailing = amount.isNotEmpty || showChevron;
    if (meta.isEmpty && count.isEmpty && !hasTrailing) return const [];

    return [
      const SizedBox(height: UISpace.space1),
      Row(
        mainAxisAlignment: meta.isEmpty && count.isEmpty ? MainAxisAlignment.end : MainAxisAlignment.end,
        children: [
          if (meta.isNotEmpty)
            Caption(
              meta,
              color: AppColors.fgMuted,
              overflow: TextOverflow.ellipsis,
            ),

          if (meta.isNotEmpty && count.isNotEmpty)
            Container(
              width: UISpace.space1,
              height: UISpace.space1,
              margin: const EdgeInsets.symmetric(horizontal: UISpace.space1),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.bgMuted,
              ),
            ),

          if (count.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: UISpace.space1, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.bgMuted,
                borderRadius: UIRadius.sm,
              ),
              child: CaptionSmall(
                count,
                color: AppColors.fgMuted,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          Spacer(),
          if (hasTrailing) ...[
            const SizedBox(width: UISpace.space1),
            if (amount.isNotEmpty)
              Expanded(
                flex: 100,
                child: LabelBold(
                  amount,
                  color: AppColors.primary,
                  align: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (showChevron) ...[
              const SizedBox(width: 2),
              const Icon(Icons.chevron_right_rounded, size: UISpace.iconS, color: AppColors.fgFaint),
            ],
          ],
        ],
      ),
    ];
  }
}
