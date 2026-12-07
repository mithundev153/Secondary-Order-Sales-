import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/theme/app_shadows.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';

/// Geometry shared by the controls that sit side by side on a product row — [SoQtyStepper] and
/// [SoPackDropdown] — so the two line up at their top and bottom edges.
abstract final class SoControlStyle {
  static const double height = UISpace.space8;
  static const double borderWidth = 1.2;
  static const BorderRadius radius = UIRadius.sm;
  static const double dividerHeight = UISpace.space4;
}

/// A catalogue category: a tappable header — its name, how many of its products are in the order
/// with a progress bar, the caret — and, while expanded, [body] under it.
class SoCategoryCard extends StatelessWidget {
  final String categoryName;
  final int itemCount;
  final int selectedCount;
  final bool isExpanded;
  final VoidCallback onTap;
  final Widget? body;

  const SoCategoryCard({
    super.key,
    required this.categoryName,
    required this.itemCount,
    this.selectedCount = 0,
    required this.isExpanded,
    required this.onTap,
    this.body,
  });

  @override
  Widget build(BuildContext context) {
    final total = itemCount;
    final selected = total > 0 ? selectedCount.clamp(0, total) : 0;
    final allSelected = total > 0 && selected >= total;
    final accent = allSelected ? AppColors.success : AppColors.primary;

    return Container(
      margin: const EdgeInsets.only(top: UISpace.space2),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: AppColors.bgDefault, borderRadius: UIRadius.md, boxShadow: AppShadows.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.all(UISpace.space3),
              color: isExpanded ? accent.withValues(alpha: 0.08) : AppColors.bgDefault,
              child: Row(
                children: [
                  Container(
                    width: UISpace.space8,
                    height: UISpace.space8,
                    decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), shape: BoxShape.circle),
                    child: Icon(Icons.grid_view_rounded, size: UISpace.iconS, color: accent),
                  ),
                  const SizedBox(width: UISpace.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LabelBold(categoryName, maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: UISpace.space1),
                        Row(
                          children: [
                            Eyebrow('$selected/$total', color: accent),
                            const SizedBox(width: UISpace.space3),
                            Expanded(
                              child: AnimatedProgressBarWidget(
                                value: total > 0 ? selected / total : 0.0,
                                activeColor: accent,
                                trackColor: accent.withValues(alpha: 0.15),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: UISpace.space2),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.keyboard_arrow_down_rounded, size: UISpace.iconM, color: accent),
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded && body != null)
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.bgDefault,
                border: Border(top: BorderSide(color: AppColors.borderDefault)),
              ),
              child: body,
            ),
        ],
      ),
    );
  }
}

/// How one fragment of a row's meta line reads.
enum SoRowMetaStyle { emphasis, normal, warning, info }

/// One fragment of the line under a product's name; fragments are joined with dots.
class SoRowMeta {
  final String text;
  final SoRowMetaStyle style;

  const SoRowMeta(this.text, {this.style = SoRowMetaStyle.normal});
}

/// A product line in the catalogue: thumbnail, name, meta line ("TP ৳120 / Pcs · Stock 40"), an
/// optional status pill, then the quantity stepper with the pack beside it and the offer at the end.
/// Takes ready-made strings and controls; the page does the arithmetic.
class SoProductRow extends StatelessWidget {
  final String name;
  final List<SoRowMeta> meta;
  final Widget? statusBadge;
  final Widget? qtyControl;
  final Widget? packControl;
  final Widget? trailingAction;

  /// A red warning under the controls, e.g. "More than the stock".
  final String? footerNote;
  final VoidCallback? onRemove;
  final String? removeLabel;
  final bool showBottomBorder;

  const SoProductRow({
    super.key,
    required this.name,
    this.meta = const [],
    this.statusBadge,
    this.qtyControl,
    this.packControl,
    this.trailingAction,
    this.footerNote,
    this.onRemove,
    this.removeLabel,
    this.showBottomBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final hasControls = qtyControl != null || packControl != null || trailingAction != null;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgDefault,
        border: showBottomBorder ? const Border(bottom: BorderSide(color: AppColors.borderDefault)) : null,
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(UISpace.space3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DetailProductThumb(),
                const SizedBox(width: UISpace.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(right: onRemove != null ? UISpace.space6 : 0),
                        child: Label(name),
                      ),
                      if (meta.isNotEmpty || statusBadge != null) ...[
                        const SizedBox(height: UISpace.space1 / 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: _MetaLine(meta: meta),
                              ),
                            ),
                            ?statusBadge,
                          ],
                        ),
                      ],
                      if (hasControls) ...[
                        const SizedBox(height: UISpace.space2),
                        Row(
                          children: [
                            ?qtyControl,
                            if (qtyControl != null && packControl != null) const SizedBox(width: UISpace.space2),
                            // The pack takes the width left beside the stepper and hugs its label inside it, so
                            // it never has to share that width with a spacer.
                            Expanded(
                              child: Align(alignment: Alignment.centerLeft, child: packControl ?? const SizedBox.shrink()),
                            ),
                            if (trailingAction case final action?) ...[const SizedBox(width: UISpace.space2), action],
                          ],
                        ),
                      ],
                      if (footerNote case final note?) ...[
                        const SizedBox(height: UISpace.space2),
                        Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded, size: UISpace.iconXs, color: AppColors.danger),
                            const SizedBox(width: UISpace.space1),
                            Expanded(child: CaptionSmall(note, color: AppColors.danger)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (onRemove case final remove?)
            Positioned(
              top: 0,
              right: 0,
              child: Tooltip(
                message: removeLabel ?? '',
                child: GestureDetector(
                  onTap: remove,
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: UISpace.space10,
                    height: UISpace.space10,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(UISpace.space1),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withValues(alpha: 0.10),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.danger.withValues(alpha: 0.20)),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: UISpace.iconXs,
                          color: AppColors.danger.withValues(alpha: 0.75),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  final List<SoRowMeta> meta;

  const _MetaLine({required this.meta});

  Widget _text(SoRowMeta item) => switch (item.style) {
    SoRowMetaStyle.emphasis => Eyebrow(item.text, color: AppColors.primary),
    SoRowMetaStyle.normal => Caption(item.text, color: AppColors.fgMuted),
    SoRowMetaStyle.warning => Caption(item.text, color: AppColors.danger),
    SoRowMetaStyle.info => Caption(item.text, color: AppColors.info700),
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < meta.length; i++) ...[
          if (i > 0) ...[
            const SizedBox(width: UISpace.space1),
            Container(
              width: 3,
              height: 3,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.fgFaint),
            ),
            const SizedBox(width: UISpace.space1),
          ],
          _text(meta[i]),
        ],
      ],
    );
  }
}

/// The compact pill at the end of a row's meta line: "Out of stock", "MSL".
class SoRowStatusBadge extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color background;
  final Color ink;

  const SoRowStatusBadge({
    super.key,
    required this.text,
    required this.icon,
    required this.background,
    required this.ink,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: UISpace.space24),
      child: Container(
        margin: const EdgeInsets.only(left: UISpace.space1),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(color: background, borderRadius: UIRadius.pill),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: ink),
            const SizedBox(width: 3),
            Flexible(child: CaptionSmall(text, overflow: TextOverflow.ellipsis, color: ink)),
          ],
        ),
      ),
    );
  }
}

/// The − / quantity / + control on every product row; a tap on the figure types a quantity.
/// [atLimit] paints it red (more than the stock).
class SoQtyStepper extends StatelessWidget {
  final double quantity;
  final bool atLimit;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final VoidCallback? onQtyTap;

  const SoQtyStepper({
    super.key,
    required this.quantity,
    this.atLimit = false,
    this.onDecrement,
    this.onIncrement,
    this.onQtyTap,
  });

  bool get _hasQty => quantity > 0;

  Color get _bg =>
      atLimit ? AppColors.danger.withValues(alpha: 0.06) : (_hasQty ? AppColors.success.withValues(alpha: 0.08) : AppColors.bgDefault);

  Color get _border =>
      atLimit ? AppColors.danger.withValues(alpha: 0.4) : (_hasQty ? AppColors.success.withValues(alpha: 0.35) : AppColors.borderStrong);

  Color get _ink => atLimit ? AppColors.danger : AppColors.fgDefault;

  @override
  Widget build(BuildContext context) {
    final divider = Center(child: Container(width: 1, height: SoControlStyle.dividerHeight, color: _border));

    return SizedBox(
      height: SoControlStyle.height,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: SoControlStyle.radius,
          border: Border.all(color: _border, width: SoControlStyle.borderWidth),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StepButton(
              icon: Icons.remove_rounded,
              onTap: _hasQty ? onDecrement : null,
              color: _hasQty ? _ink : AppColors.fgFaint,
            ),
            divider,
            GestureDetector(
              onTap: onQtyTap,
              behavior: HitTestBehavior.opaque,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: UISpace.space8, maxWidth: UISpace.space16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: UISpace.space1),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: CaptionBold(
                        quantity.toStringAsFixed(quantity == quantity.roundToDouble() ? 0 : 2),
                        color: _ink,
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            divider,
            _StepButton(
              icon: Icons.add_rounded,
              onTap: onIncrement,
              color: onIncrement == null ? AppColors.fgFaint : _ink,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color color;

  const _StepButton({required this.icon, required this.onTap, required this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: UISpace.space8,
        child: Center(child: Icon(icon, size: UISpace.iconXs, color: color)),
      ),
    );
  }
}

/// One pack the [SoPackDropdown] offers, with its price already worked out.
class SoPackOption {
  final int id;
  final String name;
  final String? priceLabel;

  const SoPackOption({required this.id, required this.name, this.priceLabel});
}

/// The pack beside the stepper ("Pcs ▾"). Filled blue while the product is in the cart. With one
/// pack it is a plain badge.
class SoPackDropdown extends StatelessWidget {
  final List<SoPackOption> options;
  final int selectedId;
  final ValueChanged<int>? onChanged;
  final bool isActive;

  const SoPackDropdown({
    super.key,
    required this.options,
    required this.selectedId,
    this.onChanged,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();
    final selected = options.firstWhere((o) => o.id == selectedId, orElse: () => options.first);
    final canOpen = onChanged != null && options.length > 1;
    final fg = isActive ? AppColors.fgInverse : AppColors.fgMuted;

    final badge = Container(
      height: SoControlStyle.height,
      padding: const EdgeInsets.symmetric(horizontal: UISpace.space2),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : AppColors.bgDefault,
        borderRadius: SoControlStyle.radius,
        border: Border.all(
          color: isActive ? AppColors.primary : AppColors.borderStrong,
          width: SoControlStyle.borderWidth,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Eyebrow(selected.name, color: fg, maxLines: 1, overflow: TextOverflow.ellipsis)),
          if (options.length > 1) ...[
            const SizedBox(width: 2),
            Icon(Icons.keyboard_arrow_down_rounded, size: UISpace.iconSm, color: fg),
          ],
        ],
      ),
    );

    if (!canOpen) return badge;

    return PopupMenuButton<int>(
      initialValue: selected.id,
      onSelected: onChanged,
      color: AppColors.bgDefault,
      shape: const RoundedRectangleBorder(borderRadius: UIRadius.md),
      itemBuilder: (context) => [
        for (final option in options)
          PopupMenuItem<int>(
            value: option.id,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: BodySmall(option.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                if (option.priceLabel case final price?) ...[
                  const SizedBox(width: UISpace.space4),
                  Eyebrow(price, color: AppColors.primary),
                ],
              ],
            ),
          ),
      ],
      child: badge,
    );
  }
}

/// The trade-offer icon at the end of a row's controls: a gift on an amber square, as tall as the
/// stepper. A tap opens the offer's details.
class SoOfferButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback onTap;

  const SoOfferButton({super.key, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: DashboardPressable(
          onTap: onTap,
          child: Container(
            width: SoControlStyle.height,
            height: SoControlStyle.height,
            decoration: BoxDecoration(
              color: AppColors.tradeOfferBg,
              borderRadius: SoControlStyle.radius,
              border: Border.all(color: AppColors.warning100, width: SoControlStyle.borderWidth),
            ),
            child: const Icon(Icons.card_giftcard_rounded, size: UISpace.iconS, color: AppColors.warning700),
          ),
        ),
      ),
    );
  }
}

/// The "nothing here" / "that failed" state of a catalogue list, inside a scrollable so
/// pull-to-refresh still works above it.
class SoMessageView extends StatelessWidget {
  final String message;
  final IconData? icon;
  final Widget? action;

  const SoMessageView({super.key, required this.message, this.icon, this.action});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: UISpace.space20 * 4,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon case final glyph?) ...[
                  Icon(glyph, size: UISpace.iconL, color: AppColors.fgFaint),
                  const SizedBox(height: UISpace.space3),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: UISpace.paddingM),
                  child: BodySmall(message, color: AppColors.fgMuted, align: TextAlign.center),
                ),
                if (action case final button?) ...[const SizedBox(height: UISpace.space2), button],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
