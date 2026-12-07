import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/error/error_text.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/core/utils/asset_icons.dart';
import 'package:secondary_sales/core/utils/date_time_helper.dart';
import 'package:secondary_sales/core/utils/ui_spacing.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:secondary_sales/features/auth/presentation/bloc/auth_state.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';
import 'package:secondary_sales/features/secondary_order/domain/pricing/so_pricing.dart';
import 'package:secondary_sales/features/secondary_order/presentation/cubit/so_cart_cubit.dart';
import 'package:secondary_sales/features/secondary_order/presentation/widgets/so_widgets.dart';
import 'package:secondary_sales/l10n/app_localizations.dart';

/// The last step before a secondary order is submitted, in the detail design: the gradient header
/// with what the order comes to and the outlet, then the items — each line's offer discount, its
/// free goods after it — payment and delivery, the payment summary, a note for the distributor,
/// who is involved and the order's dates, with the submit button pinned to the bottom.
///
/// Shares the products page's [SoCartCubit]; "Edit" goes back to it.
class SoReviewPage extends StatefulWidget {
  const SoReviewPage({super.key});

  @override
  State<SoReviewPage> createState() => _SoReviewPageState();
}

class _SoReviewPageState extends State<SoReviewPage> {
  static const int _noteMaxLength = 300;

  /// Set while a submit is on its way, so a second tap does nothing.
  bool _sending = false;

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
    if (_sending) return;
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<SoCartCubit>();
    final navigator = Navigator.of(context);

    if (state.overStock.isNotEmpty) {
      AppSnackBar.showWarning(
        context: context,
        message: l.soOverStockSubmit(state.overStock.map((line) => line.product.name).join(', ')),
      );
      return;
    }

    _sending = true;
    final order = await cubit.submit();
    _sending = false;
    if (!mounted) return;
    if (order == null) {
      final failure = cubit.state.submitFailure;
      await AppErrorDialog.show(context: context, message: failure == null ? null : ErrorText.ofFailure(l, failure));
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
    return BlocBuilder<SoCartCubit, SoCartState>(
      // The note field keeps its own text; a keystroke need not rebuild every card.
      buildWhen: (previous, current) => previous.copyWith(note: '') != current.copyWith(note: ''),
      builder: (context, state) => _page(context, state),
    );
  }

  Widget _page(BuildContext context, SoCartState state) {
    final l = AppLocalizations.of(context)!;
    final pricing = state.pricing;
    final outlet = state.outlet;
    final now = DateTime.now();
    final auth = context.read<AuthBloc>().state;
    final user = auth is Authenticated ? auth.user : null;
    final hasOffer = pricing.discount > 0 || pricing.freePieces > 0;

    return DetailHeroScaffold(
      bar: (layout) => DetailHeroBar(
        title: l.soReviewTitle,
        subtitle: l.soNewTitle,
        gutter: layout.gutter,
        maxContentWidth: layout.maxContentWidth,
        onBack: () => Navigator.of(context).maybePop(),
        actionIcon: AssetIcons.pencil,
        actionLabel: l.soEditItems,
        onAction: () => Navigator.of(context).maybePop(),
      ),
      hero: (layout) => DetailHero(
        overlap: layout.overlap,
        gutter: layout.gutter,
        maxContentWidth: layout.maxContentWidth,
        chips: [
          DetailHeroChip(label: l.soNotSubmitted, icon: AssetIcons.pencil, fill: AppColors.bgMuted, ink: AppColors.fgSoft),
          if (hasOffer)
            DetailHeroChip(
              label: l.soOfferApplied,
              icon: AssetIcons.gift,
              fill: AppColors.warning50,
              ink: AppColors.warning700,
            ),
        ],
        amount: DetailHeroAmount(label: l.soNetPayable, amount: pricing.net, format: money, date: now),
        breakdown: DetailHeroBreakdown(
          figures: [
            DetailHeroFigure(label: l.soGross, value: money(pricing.gross)),
            if (pricing.discount > 0) DetailHeroFigure(label: l.soDiscountTotal, value: '− ${money(pricing.discount)}'),
          ],
        ),
        party: DetailHeroPartyCard(
          icon: AssetIcons.store,
          name: outlet.name,
          subtitle: [outlet.code, outlet.market].where((part) => part.isNotEmpty).join(' · '),
        ),
      ),
      cards: [
        KeyedSubtree(key: const ValueKey('items'), child: _ItemsCard(pricing: pricing)),
        KeyedSubtree(
          key: const ValueKey('payment'),
          child: _PaymentCard(state: state, onPickDate: () => _pickDate(state)),
        ),
        KeyedSubtree(key: const ValueKey('summary'), child: _SummaryCard(pricing: pricing)),
        DetailNoteInputCard(
          key: const ValueKey('note'),
          title: l.soNoteTitle,
          badge: l.soOptional,
          hintText: l.soNoteHint,
          initialValue: state.note,
          maxLength: _noteMaxLength,
          onChanged: context.read<SoCartCubit>().setNote,
        ),
        DetailContactsCard(
          key: const ValueKey('contacts'),
          title: l.soOutletAndTeam,
          rows: [
            if (outlet.owner.isNotEmpty)
              DetailContactRow(
                avatar: DetailInitialsAvatar(name: outlet.owner),
                label: l.soOwner,
                value: outlet.owner,
              ),
            if (outlet.phone.isNotEmpty)
              DetailContactRow(
                avatar: const DetailIconAvatar(icon: AssetIcons.phone, fill: AppColors.brand50, ink: AppColors.primary),
                label: l.soOutletPhone,
                value: outlet.phone,
              ),
            if (DetailContactsCard.oneLine(outlet.address).isNotEmpty)
              DetailContactRow(
                avatar: const DetailIconAvatar(icon: AssetIcons.mapPin, fill: AppColors.bgMuted, ink: AppColors.fgSoft),
                label: l.soAddress,
                value: DetailContactsCard.oneLine(outlet.address),
              ),
            if (user != null && user.name.isNotEmpty)
              DetailContactRow(
                avatar: DetailInitialsAvatar(name: user.name),
                label: l.soTakenBy,
                value: user.name,
                trailing: switch (DetailContactsCard.roleLabel(l, user.role)) {
                  final role? => Caption(role, color: AppColors.fgMuted),
                  null => null,
                },
              ),
          ],
        ),
        DetailInfoCard(
          key: const ValueKey('info'),
          rows: [
            (l.soOrderNumber, l.soOrderNumberOnSubmit),
            (l.soOrderDate, DateTimeHelper.toDate(date: now)),
            (l.soDeliveryDate, DateTimeHelper.toDate(date: state.deliveryDate)),
            if (outlet.market.isNotEmpty) (l.soMarket, outlet.market),
            (l.soPaymentTitle, paymentLabel(l, state.payment)),
          ],
        ),
      ],
      footer: DetailSubmitFooter(
        amountLabel: l.soNetPayable,
        amount: money(pricing.net),
        buttonText: l.soSubmit,
        isLoading: state.submitting,
        onSubmit: state.cart.isEmpty ? null : () => _submit(state),
        notice: state.overStock.isNotEmpty
            ? DetailFooterNote(
                icon: AssetIcons.triangleAlert,
                text: l.soOverStockNote(state.overStock.length),
                iconColor: AppColors.danger,
              )
            : pricing.nextInvoiceOffer == null
            ? null
            : DetailFooterNote(
                icon: AssetIcons.badgePercent,
                text: l.soNextOffer(
                  money(pricing.nextInvoiceOffer!.minAmount - (pricing.gross - pricing.lineDiscount)),
                  qtyText(pricing.nextInvoiceOffer!.percent),
                ),
                iconColor: AppColors.warning700,
              ),
      ),
    );
  }
}

/// The goods on the order: how much of each pack in total, then the lines — each product's free
/// goods straight after it.
class _ItemsCard extends StatelessWidget {
  final SoPricing pricing;

  const _ItemsCard({required this.pricing});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final tiles = <(PricedLine, bool)>[
      for (final line in pricing.lines) ...[(line, false), if (line.freeQty > 0) (line, true)],
    ];
    final freeCount = pricing.lines.where((line) => line.freeQty > 0).length;

    return DashboardSectionCard(
      title: l.soItems,
      trailingText: [
        l.soProductCount(pricing.lines.length),
        if (freeCount > 0) l.soFreeCount(freeCount),
      ].join(' · '),
      spacing: UISpace.space2Half,
      elevated: true,
      children: [
        DetailUnitChips.totals([
          for (final line in pricing.lines) ...[
            (line.line.qty, line.line.pack.name),
            if (line.freeQty > 0) (line.freeQty, line.line.product.basePack.name),
          ],
        ]),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < tiles.length; i++)
              SoLineTile(priced: tiles[i].$1, free: tiles[i].$2, isFirst: i == 0, isLast: i == tiles.length - 1),
          ],
        ),
      ],
    );
  }
}

/// One line of the order: the product, its code and MRP, then quantity × rate and what it comes to
/// — with the offer's discount and the price before it, struck through. A free-goods line reads
/// "Free" with what the gift is worth.
class SoLineTile extends StatelessWidget {
  final PricedLine priced;
  final bool free;
  final bool isFirst;
  final bool isLast;

  const SoLineTile({super.key, required this.priced, this.free = false, this.isFirst = false, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final line = priced.line;
    final product = line.product;
    final base = product.basePack;

    final strip = free
        ? DetailPriceStrip(
            fill: AppColors.tradeOfferBg,
            quantity: '${qtyText(priced.freeQty)} ${base.name}',
            rate: '· ${l.soTp(money(product.tp))}',
            total: l.soFree,
            totalColor: AppColors.warning700,
            footer: Align(
              alignment: Alignment.centerRight,
              child: Caption(l.soWorth(money(product.tp * priced.freeQty)), color: AppColors.warning700),
            ),
          )
        : DetailPriceStrip(
            quantity: '${qtyText(line.qty)} ${line.pack.name}',
            rate: '× ${money(line.unitPrice)}',
            total: money(priced.net),
            footer: priced.discount > 0
                ? Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: DetailDiscountBadge(text: money(priced.discount)),
                        ),
                      ),
                      const SizedBox(width: UISpace.space2),
                      Caption(
                        money(line.gross),
                        color: AppColors.warning700,
                        decoration: TextDecoration.lineThrough,
                        decorationColor: AppColors.warning700,
                      ),
                    ],
                  )
                : null,
          );

    return DetailLineTile(
      thumb: DetailProductThumb(free: free),
      name: product.name,
      meta: DetailProductMeta(code: product.code, mrp: free ? null : product.mrp * line.pack.factor),
      strip: strip,
      footer: !free && line.overStock
          ? Row(
              children: [
                const Icon(Icons.warning_amber_rounded, size: UISpace.iconXs, color: AppColors.danger),
                const SizedBox(width: UISpace.space1),
                Expanded(child: CaptionSmall(l.soOverStock, color: AppColors.danger)),
              ],
            )
          : null,
      isFirst: isFirst,
      isLast: isLast,
    );
  }
}

/// Cash or credit, and the delivery date.
class _PaymentCard extends StatelessWidget {
  final SoCartState state;
  final VoidCallback onPickDate;

  const _PaymentCard({required this.state, required this.onPickDate});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<SoCartCubit>();
    final due = state.outlet.due;

    return DashboardSectionCard(
      title: l.soPaymentAndDelivery,
      spacing: UISpace.space3,
      children: [
        DashboardSegmentedControl(
          labels: [l.soPaymentCash, l.soPaymentCredit],
          selected: state.payment.index,
          onSelected: (index) => cubit.setPayment(PaymentType.values[index]),
        ),
        if (state.payment == PaymentType.credit && due > 0)
          DetailFooterNote(icon: AssetIcons.info, text: l.soCreditDueNote(money(due)), iconColor: AppColors.warning700),
        Eyebrow(l.soDeliveryDate, color: AppColors.fgMuted),
        FilterDropdownBox(
          icon: Icons.local_shipping_outlined,
          label: DateTimeHelper.toDate(date: state.deliveryDate),
          isActive: true,
          onTap: onPickDate,
        ),
      ],
    );
  }
}

/// Items subtotal down to what the outlet pays.
class _SummaryCard extends StatelessWidget {
  final SoPricing pricing;

  const _SummaryCard({required this.pricing});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final freeWorth = pricing.lines.fold(0.0, (sum, line) => sum + line.freeQty * line.line.product.tp);
    final invoiceOffer = pricing.invoiceOffer;
    final saved = pricing.discount + freeWorth;

    return DetailPaymentSummaryCard(
      title: l.soPaymentSummary,
      rows: [
        DetailSummaryRow(label: l.soItemsSubtotal, note: l.soProductCount(pricing.lines.length), value: money(pricing.gross)),
        if (pricing.freePieces > 0)
          DetailSummaryRow(label: l.soFreeItems, note: l.soWorth(money(freeWorth)), value: money(0)),
        if (pricing.lineDiscount > 0)
          DetailSummaryRow(
            label: l.soProductDiscount,
            value: '− ${money(pricing.lineDiscount)}',
            valueColor: AppColors.success700,
          ),
        if (invoiceOffer != null && pricing.invoiceDiscount > 0)
          DetailSummaryRow(
            label: l.soInvoiceDiscount(qtyText(invoiceOffer.percent)),
            value: '− ${money(pricing.invoiceDiscount)}',
            valueColor: AppColors.success700,
          ),
        if (pricing.rounding != 0) DetailSummaryRow(label: l.soRounding, value: money(pricing.rounding)),
      ],
      totalLabel: l.soNetPayable,
      total: money(pricing.net),
      note: saved > 0 ? DetailOfferNote(text: l.soOfferBanner(money(saved))) : null,
    );
  }
}
