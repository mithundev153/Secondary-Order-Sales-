import 'package:flutter/material.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/button_token.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/primary_button_widget.dart';
import 'package:secondary_sales/core/presentation/smart/buttons/secondary_button_widget.dart';
import 'package:secondary_sales/core/presentation/smart/dialogs/qty_lot_option.dart';
import 'package:secondary_sales/core/presentation/smart/texts/bodys.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/app_number_format.dart';
import 'package:secondary_sales/core/utils/currency_input_formatter.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

class QtyInputDialog {
  static Future<({double qty, int? lotId})?> show({
    required BuildContext context,
    required String productName,
    required double currentQty,
    /// Null leaves the quantity uncapped and hides the "max" caption.
    double? maxQty,
    String unit = 'EA',
    List<QtyLotOption> options = const [],
    int? currentLotId,
  }) async {
    final ctrl = TextEditingController(
      text: currentQty > 0 ? AppNumberFormat.formatQuantity(currentQty) : '',
    );

    int? initialLot = currentLotId;
    if (initialLot == null && options.isNotEmpty) {
      initialLot = options.where((o) => o.isFefoDefault).map((o) => o.lotId).firstOrNull ?? options.first.lotId;
    }

    return showDialog<({double qty, int? lotId})>(
      context: context,
      builder: (ctx) {
        final l10 = AppLocalizations.of(ctx)!;

        return StatefulBuilder(
          builder: (ctx, setState) {
            int? selectedLot = initialLot;
            final mq = MediaQuery.of(ctx);
            final bottomInset = mq.viewInsets.bottom;
            final safeBottom = mq.padding.bottom;
            final availableHeight = mq.size.height - bottomInset - safeBottom;

            double? effectiveMax = maxQty;
            if (options.isNotEmpty && selectedLot != null) {
              final lot = options.where((o) => o.lotId == selectedLot).firstOrNull;
              if (lot != null) effectiveMax = lot.quantity;
            }

            return Align(
              alignment: Alignment.center,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  UISpace.paddingL,
                  availableHeight * 0.1,
                  UISpace.paddingL,
                  bottomInset + safeBottom + UISpace.paddingL,
                ),
                child: Material(
                  borderRadius: UIRadius.xl,
                  color: AppColors.bgDefault,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: availableHeight * 0.85),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(UISpace.paddingL),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: UISpace.space10,
                                height: UISpace.space10,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.08),
                                  borderRadius: UIRadius.md,
                                ),
                                child: const Icon(Icons.edit_outlined, color: AppColors.primary, size: UISpace.iconS),
                              ),
                              const SizedBox(width: UISpace.space3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Label(productName),
                                    if (effectiveMax case final max?) ...[
                                      const SizedBox(height: UISpace.space1),
                                      Caption(
                                        l10.maxQuantity(AppNumberFormat.formatQuantity(max), unit),
                                        color: AppColors.fgMuted,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: UISpace.space4),
                          const Divider(height: 1),
                          const SizedBox(height: UISpace.space4),

                          if (options.isNotEmpty) ...[
                            Caption(l10.batchCol, color: AppColors.fgMuted),
                            const SizedBox(height: UISpace.space2),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.bgMuted,
                                borderRadius: UIRadius.md,
                                border: Border.all(color: AppColors.borderDefault),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  value: selectedLot,
                                  isExpanded: true,
                                  padding: const EdgeInsets.symmetric(horizontal: UISpace.space3),
                                  borderRadius: UIRadius.md,
                                  dropdownColor: AppColors.bgDefault,
                                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.fgMuted),
                                  items: options.map((opt) {
                                    final expiry = opt.expiryLabel != null ? '${opt.expiryLabel} · ' : '';
                                    return DropdownMenuItem<int>(
                                      value: opt.lotId,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(child: Label(opt.batchNumber)),
                                              if (opt.isFefoDefault) ...[
                                                const SizedBox(width: UISpace.space2),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: UISpace.space1,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.primary.withValues(alpha: 0.1),
                                                    borderRadius: UIRadius.xs,
                                                  ),
                                                  child: Caption(l10.recommended, color: AppColors.primary),
                                                ),
                                              ],
                                            ],
                                          ),
                                          // TP leads — it is what the line is
                                          // priced on. MRP trails it, muted,
                                          // for reference only. Kept on one
                                          // line so the item still fits the
                                          // dropdown's fixed row height.
                                          Row(
                                            children: [
                                              Eyebrow(
                                                'TP ৳${AppNumberFormat.currency.format(opt.tp)}',
                                                color: AppColors.primary,
                                              ),
                                              if (opt.mrp > 0) ...[
                                                const SizedBox(width: UISpace.space1),
                                                Caption(
                                                  'MRP ৳${AppNumberFormat.currency.format(opt.mrp)}',
                                                  color: AppColors.fgMuted,
                                                ),
                                              ],
                                              const SizedBox(width: UISpace.space1),
                                              Flexible(
                                                child: Caption(
                                                  '· $expiry${AppNumberFormat.formatQuantity(opt.quantity)} $unit',
                                                  color: AppColors.fgMuted,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val == null) return;
                                    setState(() {
                                      initialLot = val;
                                      selectedLot = val;
                                    });
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: UISpace.space4),
                          ],

                          Caption(l10.enterQuantity, color: AppColors.fgMuted),
                          const SizedBox(height: UISpace.space2),
                          TextField(
                            controller: ctrl,
                            autofocus: options.isEmpty,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [CurrencyInputFormatter()],
                            style: const TextStyle(
                              fontSize: UISpace.space6,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              hintText: '0',
                              hintStyle: const TextStyle(
                                fontSize: UISpace.space6,
                                fontWeight: FontWeight.w700,
                                color: AppColors.fgFaint,
                              ),
                              filled: true,
                              fillColor: AppColors.bgMuted,
                              border: OutlineInputBorder(
                                borderRadius: UIRadius.md,
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: UIRadius.md,
                                borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                              ),
                              suffixText: unit,
                              suffixStyle: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.fgMuted,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: UISpace.space4,
                                vertical: UISpace.space4,
                              ),
                            ),
                          ),

                          const SizedBox(height: UISpace.space4),

                          Row(
                            children: [
                              Expanded(
                                child: SecondaryButtonWidget(
                                  size: ButtonSize.md,
                                  text: l10.cancel,
                                  onPressed: () => Navigator.pop(ctx),
                                ),
                              ),
                              const SizedBox(width: UISpace.space2),
                              Expanded(
                                child: PrimaryButtonWidget(
                                  size: ButtonSize.md,
                                  text: l10.okay,
                                  onPressed: () {
                                    final val = AppNumberFormat.parseAmount(ctrl.text);
                                    Navigator.pop(ctx, (
                                      qty: effectiveMax == null
                                          ? (val < 0 ? 0.0 : val)
                                          : val.clamp(0, effectiveMax).toDouble(),
                                      lotId: options.isNotEmpty ? selectedLot : null,
                                    ));
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
