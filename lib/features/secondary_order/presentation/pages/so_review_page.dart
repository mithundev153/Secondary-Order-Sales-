import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:primary_order/core/error/error_text.dart';
import 'package:primary_order/core/presentation/smart/smart.dart';
import 'package:primary_order/core/routes/app_routes.dart';
import 'package:primary_order/core/theme/app_colors.dart';
import 'package:primary_order/core/utils/ui_spacing.dart';
import 'package:primary_order/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:primary_order/features/secondary_order/domain/pricing/so_pricing.dart';
import 'package:primary_order/features/secondary_order/presentation/cubit/so_cart_cubit.dart';
import 'package:primary_order/features/secondary_order/presentation/pages/so_outlet_picker_page.dart';
import 'package:primary_order/features/secondary_order/presentation/widgets/so_widgets.dart';
import 'package:primary_order/l10n/app_localizations.dart';

/// New order, step 3: the whole order before it goes — the outlet, what it comes to, each line
/// with its offer (still editable), the invoice offer, how it is paid, when to deliver, a note —
/// and Submit. Shares the products page's cubit.
class SoReviewPage extends StatefulWidget {
  const SoReviewPage({super.key});

  @override
  State<SoReviewPage> createState() => _SoReviewPageState();
}

class _SoReviewPageState extends State<SoReviewPage> {
  late final _note = TextEditingController(text: context.read<SoCartCubit>().state.note);

  /// Set while submitting, so the emptied cart of a sent order doesn't close this page under the
  /// success page.
  bool _sending = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate(SoCartState state) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: state.deliveryDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 30)),
    );
    if (picked != null && mounted) context.read<SoCartCubit>().setDeliveryDate(picked);
  }

  Future<void> _submit(SoCartState state) async {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<SoCartCubit>();
    final navigator = Navigator.of(context);

    if (state.overStock.isNotEmpty) {
      SmartToast.error(context, l.soOverStockSubmit(state.overStock.first.product.name));
      return;
    }

    final sure = await SmartDialog.confirm(
      context: context,
      icon: Icons.send_rounded,
      title: l.soConfirmTitle,
      message: l.soConfirmMessage(state.outlet.name, state.lineCount, money(state.pricing.net)),
      confirmText: l.soConfirmSubmit,
      cancelText: l.soBackToEdit,
    );
    if (!(sure ?? false)) return;

    cubit.setNote(_note.text);
    _sending = true;
    final order = await cubit.submit();
    if (!mounted) return;
    if (order == null) {
      _sending = false;
      final failure = cubit.state.submitFailure;
      SmartToast.error(context, failure == null ? l.somethingWentWrong : ErrorText.ofFailure(l, failure));
      return;
    }
    navigator.pushNamedAndRemoveUntil(
      AppRoutes.soSuccess,
      (route) => route.settings.name == AppRoutes.dashboard || route.isFirst,
      arguments: order,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;

    return BlocConsumer<SoCartCubit, SoCartState>(
      // Every line removed: nothing to review.
      listenWhen: (previous, current) => previous.cart.isNotEmpty && current.cart.isEmpty && !_sending,
      listener: (context, _) => Navigator.of(context).maybePop(),
      builder: (context, state) {
        final cubit = context.read<SoCartCubit>();
        final pricing = state.pricing;
        final next = pricing.nextInvoiceOffer;

        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: SmartAppBar(title: l.soReviewTitle, subtitle: l.soStepReview),
          body: ListView(
            padding: EdgeInsets.fromLTRB(
              UISpace.paddingM,
              UISpace.space4,
              UISpace.paddingM,
              MediaQuery.paddingOf(context).bottom + UISpace.space8,
            ),
            children: [
              _ReviewHero(pricing: pricing, lineCount: state.lineCount, totalQty: state.totalQty),
              const SizedBox(height: UISpace.space4),
              SoOutletCard(outlet: state.outlet),
              if (next != null) ...[
                const SizedBox(height: UISpace.space3),
                _Note(
                  icon: Icons.card_giftcard_rounded,
                  message: l.soNextOffer(money(next.minAmount - (pricing.gross - pricing.lineDiscount)), qtyText(next.percent)),
                ),
              ],
              if (state.overStock.isNotEmpty) ...[
                const SizedBox(height: UISpace.space3),
                _Note(icon: Icons.warning_amber_rounded, message: l.soOverStockNote(state.overStock.length), danger: true),
              ],
              const SizedBox(height: UISpace.space5),
              SmartCard(
                icon: Icons.list_alt_rounded,
                title: l.soLinesTitle,
                subtitle: l.soCartSummary(state.lineCount, qtyText(state.totalQty)),
                action: l.soAddMore,
                onAction: () => Navigator.of(context).maybePop(),
                padding: const EdgeInsets.fromLTRB(UISpace.paddingM, UISpace.paddingM, UISpace.paddingM, UISpace.space2),
                child: Column(
                  children: [
                    for (final (i, priced) in pricing.lines.indexed)
                      _LineTile(
                        priced: priced,
                        divider: i < pricing.lines.length - 1,
                        onQty: (qty) => cubit.setQty(priced.line.product, qty),
                        onRemove: () => cubit.remove(priced.line.product.id),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: UISpace.space4),
              SmartCard(
                icon: Icons.payments_outlined,
                iconTone: SmartTone.info,
                title: l.soPaymentTitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        for (final (i, payment) in PaymentType.values.indexed) ...[
                          if (i > 0) const SizedBox(width: UISpace.space2),
                          Expanded(
                            child: _Choice(
                              icon: payment == PaymentType.cash ? Icons.payments_rounded : Icons.credit_score_rounded,
                              label: paymentLabel(l, payment),
                              selected: state.payment == payment,
                              onTap: () => cubit.setPayment(payment),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (state.payment == PaymentType.credit && state.outlet.due > 0) ...[
                      const SizedBox(height: UISpace.space3),
                      Text(
                        l.soCreditDueNote(money(state.outlet.due)),
                        style: text.bodySmall?.copyWith(color: AppColors.danger),
                      ),
                    ],
                    const SizedBox(height: UISpace.space4),
                    SmartPressable(
                      onTap: () => _pickDate(state),
                      child: Container(
                        padding: const EdgeInsets.all(UISpace.space3),
                        decoration: BoxDecoration(
                          gradient: Smart3D.inset(AppColors.bgMuted),
                          borderRadius: UIRadius.lg,
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.local_shipping_outlined, color: AppColors.primary),
                            const SizedBox(width: UISpace.space3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(l.soDeliveryDate, style: text.labelSmall?.copyWith(color: AppColors.fgMuted)),
                                  Text(
                                    DateFormat.yMMMMEEEEd(l.localeName).format(state.deliveryDate),
                                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.fgDefault),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.edit_calendar_rounded, color: AppColors.fgMuted),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: UISpace.space4),
              SmartCard(
                icon: Icons.calculate_outlined,
                iconTone: SmartTone.success,
                title: l.soTotalsTitle,
                child: Column(
                  children: [
                    SoFactRow(label: l.soGross, value: money(pricing.gross)),
                    if (pricing.lineDiscount > 0) SoFactRow(label: l.soProductDiscount, value: '− ${money(pricing.lineDiscount)}'),
                    if (pricing.invoiceDiscount > 0)
                      SoFactRow(
                        label: l.soInvoiceDiscount(qtyText(pricing.invoiceOffer!.percent)),
                        value: '− ${money(pricing.invoiceDiscount)}',
                      ),
                    if (pricing.freePieces > 0) SoFactRow(label: l.soFreeItems, value: l.soPieces(qtyText(pricing.freePieces))),
                    SoFactRow(label: l.soRounding, value: money(pricing.rounding)),
                    const Divider(height: UISpace.space5),
                    SoFactRow(label: l.soNetPayable, value: money(pricing.net), strong: true),
                  ],
                ),
              ),
              const SizedBox(height: UISpace.space4),
              SmartCard(
                icon: Icons.sticky_note_2_outlined,
                iconTone: SmartTone.warning,
                title: l.soNoteTitle,
                child: SmartTextField(controller: _note, hint: l.soNoteHint, maxLines: 3, maxLength: 300, onChanged: cubit.setNote),
              ),
            ],
          ),
          bottomNavigationBar: SoCartBar(
            lineCount: state.lineCount,
            totalQty: state.totalQty,
            total: pricing.net,
            buttonLabel: l.soSubmit,
            buttonIcon: Icons.send_rounded,
            loading: state.submitting,
            onPressed: state.submitting || state.cart.isEmpty ? null : () => _submit(state),
          ),
        );
      },
    );
  }
}

/// What the order comes to, on the brand gradient: net payable, the saving, lines and quantity.
class _ReviewHero extends StatelessWidget {
  final SoPricing pricing;
  final int lineCount;
  final double totalQty;

  const _ReviewHero({required this.pricing, required this.lineCount, required this.totalQty});

  static const _radius = BorderRadius.all(Radius.circular(24));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;

    Widget figure(String label, String value) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space2Half),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: UIRadius.lg,
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: Colors.white)),
            ),
            Text(label, style: text.labelSmall?.copyWith(color: Colors.white70)),
          ],
        ),
      ),
    );

    return Smart3DBox(
      radius: _radius,
      depth: SmartDepth.high,
      lipColor: AppColors.brand800,
      shadowTint: AppColors.primary,
      child: ClipRRect(
        borderRadius: _radius,
        child: Stack(
          children: [
            const Positioned.fill(child: DashboardHeaderGradient()),
            Padding(
              padding: const EdgeInsets.all(UISpace.space5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.soNetPayable, style: text.labelLarge?.copyWith(color: Colors.white70)),
                  const SizedBox(height: UISpace.space1),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      money(pricing.net),
                      style: text.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
                  if (pricing.discount > 0)
                    Text(
                      l.soYouSave(money(pricing.discount)),
                      style: text.bodySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  const SizedBox(height: UISpace.space4),
                  Row(
                    children: [
                      figure(l.soFigureLines, '$lineCount'),
                      const SizedBox(width: UISpace.space2),
                      figure(l.soFigureQty, qtyText(totalQty)),
                      const SizedBox(width: UISpace.space2),
                      figure(l.soFreeItems, qtyText(pricing.freePieces)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One line on review: name, qty × price, its offer (free pieces or money off), amount, and its
/// stepper and remove.
class _LineTile extends StatelessWidget {
  final PricedLine priced;
  final bool divider;
  final ValueChanged<double> onQty;
  final VoidCallback onRemove;

  const _LineTile({required this.priced, required this.divider, required this.onQty, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final line = priced.line;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: UISpace.space3),
      decoration: BoxDecoration(
        border: divider ? const Border(bottom: BorderSide(color: AppColors.borderDefault)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SoProductBadge(name: line.product.name, categoryId: line.product.categoryId, size: 40),
              const SizedBox(width: UISpace.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.fgDefault),
                    ),
                    Text(
                      '${qtyText(line.qty)} ${line.pack.name} × ${money(line.unitPrice)}',
                      style: text.bodySmall?.copyWith(color: line.overStock ? AppColors.danger : AppColors.fgMuted),
                    ),
                    if (priced.freeQty > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: UISpace.space1),
                        child: SoOfferChip(label: l.soFreeGot(qtyText(priced.freeQty))),
                      )
                    else if (priced.discount > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: UISpace.space1),
                        child: SoOfferChip(label: l.soDiscountGot(money(priced.discount))),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    money(priced.net),
                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.fgDefault),
                  ),
                  if (priced.discount > 0)
                    Text(
                      money(line.gross),
                      style: text.labelSmall?.copyWith(
                        color: AppColors.fgMuted,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: UISpace.space2),
          Row(
            children: [
              const SizedBox(width: 40 + UISpace.space3),
              SoQtyStepper(value: line.qty, onChanged: onQty, compact: true),
              const Spacer(),
              SmartButton.ghost(label: l.soRemove, icon: Icons.close_rounded, size: SmartButtonSize.sm, onPressed: onRemove),
            ],
          ),
        ],
      ),
    );
  }
}

/// A big tappable choice (Cash / Credit), raised in brand blue when picked.
class _Choice extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Choice({required this.icon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SmartPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: UISpace.space3),
        decoration: BoxDecoration(
          gradient: selected ? Smart3D.surface(AppColors.primary) : Smart3D.surface(AppColors.bgDefault),
          borderRadius: UIRadius.lg,
          border: Border.all(color: selected ? AppColors.brand700 : AppColors.borderDefault),
          boxShadow: selected ? Smart3D.glow(AppColors.primary, alpha: 0.28, blur: 10) : Smart3D.shadow(SmartDepth.low),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: selected ? Colors.white : AppColors.fgMuted),
            const SizedBox(width: UISpace.space2),
            Text(
              label,
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: selected ? Colors.white : AppColors.fgDefault),
            ),
          ],
        ),
      ),
    );
  }
}

/// A soft note: amber by default, red when [danger].
class _Note extends StatelessWidget {
  final IconData icon;
  final String message;
  final bool danger;

  const _Note({required this.icon, required this.message, this.danger = false});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tone = danger ? SmartTone.danger : SmartTone.warning;
    return Container(
      padding: const EdgeInsets.all(UISpace.space3),
      decoration: BoxDecoration(
        gradient: Smart3D.surface(tone.soft, strength: 1.4),
        borderRadius: UIRadius.lg,
        border: Border.all(color: Smart3D.darken(tone.soft, 0.06)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: tone.ink),
          const SizedBox(width: UISpace.space2),
          Expanded(child: Text(message, style: text.bodySmall?.copyWith(color: tone.ink))),
        ],
      ),
    );
  }
}
