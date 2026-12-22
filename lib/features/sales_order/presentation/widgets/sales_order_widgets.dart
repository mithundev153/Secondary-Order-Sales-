import 'package:flutter/material.dart';
import 'package:gbserp/core/presentation/smart/smart.dart';
import 'package:gbserp/core/theme/app_colors.dart';
import 'package:gbserp/core/utils/app_number_format.dart';
import 'package:gbserp/core/utils/asset_icons.dart';
import 'package:gbserp/core/utils/ui_spacing.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';
import 'package:gbserp/l10n/app_localizations.dart';

/// `৳1,250.00`, or `$1,250.00` for a [currency] of "USD" (an L/C order).
String money(double amount, [String currency = 'BDT']) =>
    '${currency == 'USD' ? r'$' : '৳'}${AppNumberFormat.currency.format(amount)}';

/// Money short for a small box: ৳950, ৳12.5K, ৳3.25M, ৳1.2B (negative with a minus). Amounts under a
/// thousand stay in full.
String moneyShort(double amount, [String currency = 'BDT']) {
  final abs = amount.abs();
  if (abs < 1000) return money(amount, currency);
  // 999,999 rounds to 1M, not 1000K: the next unit starts where the rounding would reach 1000.
  final (value, unit) = abs >= 999.5e6 ? (abs / 1e9, 'B') : abs >= 999.5e3 ? (abs / 1e6, 'M') : (abs / 1e3, 'K');
  final fixed = value.toStringAsFixed(value >= 100 ? 0 : value >= 10 ? 1 : 2);
  // 12.50 → 12.5, 3.00 → 3; a whole number (120) stays as it is.
  final digits = fixed.contains('.') ? fixed.replaceAll(RegExp(r'\.?0+$'), '') : fixed;
  return '${amount < 0 ? '−' : ''}${currency == 'USD' ? r'$' : '৳'}$digits$unit';
}

/// `12` or `2.5`
String qtyText(double qty) => AppNumberFormat.formatQuantity(qty);

/// The words and colour of an order's status.
(String, SmartTone) salesStatusLabel(AppLocalizations l, SalesOrderStatus status) => switch (status) {
  SalesOrderStatus.draft => (l.salesStatusDraft, SmartTone.neutral),
  SalesOrderStatus.salesApproval => (l.salesStatusApproval, SmartTone.warning),
  SalesOrderStatus.zonalApproval => (l.salesStatusZonalApproval, SmartTone.info),
  SalesOrderStatus.approved => (l.salesStatusApproved, SmartTone.success),
  SalesOrderStatus.cancelled => (l.salesStatusCancelled, SmartTone.danger),
};

IconData salesStatusIcon(SalesOrderStatus status) => switch (status) {
  SalesOrderStatus.draft => Icons.edit_note_rounded,
  SalesOrderStatus.salesApproval => Icons.hourglass_top_rounded,
  SalesOrderStatus.zonalApproval => Icons.account_tree_outlined,
  SalesOrderStatus.approved => Icons.verified_rounded,
  SalesOrderStatus.cancelled => Icons.cancel_rounded,
};

/// The delivery authorisation ("DA Status") in words and colour; null before one is asked for.
(String, SmartTone)? deliveryAuthLabel(AppLocalizations l, DeliveryAuthStatus status) => switch (status) {
  DeliveryAuthStatus.none => null,
  DeliveryAuthStatus.submitted => (l.salesDaSubmitted, SmartTone.info),
  DeliveryAuthStatus.approved => (l.salesDaApproved, SmartTone.success),
};

/// How far the order is invoiced, in words and colour.
(String, SmartTone) invoiceStatusLabel(AppLocalizations l, SalesInvoiceStatus status) => switch (status) {
  SalesInvoiceStatus.nothingToInvoice => (l.salesNothingToInvoice, SmartTone.neutral),
  SalesInvoiceStatus.toInvoice => (l.salesToInvoice, SmartTone.warning),
  SalesInvoiceStatus.invoiced => (l.salesFullyInvoiced, SmartTone.success),
};

String regionLabel(AppLocalizations l, RegionType region) =>
    region == RegionType.local ? l.salesRegionLocal : l.salesRegionForeign;

String vatLabel(AppLocalizations l, VatType? vat) => switch (vat) {
  VatType.vat => l.salesVat,
  VatType.nonVat => l.salesNonVat,
  null => '—',
};

String bondLabel(AppLocalizations l, BondType? bond) => switch (bond) {
  BondType.bonded => l.salesBonded,
  BondType.nonBonded => l.salesNonBonded,
  null => '—',
};

/// One acceptance cause in words, as the web writes it.
String causeText(AppLocalizations l, AcceptanceCause cause, {String currency = 'BDT'}) => switch (cause) {
  NoExistingPrice(:final product, :final requested) => l.salesCauseNoPrice(product, money(requested, currency)),
  BelowListPrice(:final product, :final requested, :final listPrice) => l.salesCauseBelowPrice(
    product,
    money(requested, currency),
    money(listPrice, currency),
  ),
  CreditLimitExceeded(:final balanceAfter, :final creditLimit) => l.salesCauseCredit(
    money(balanceAfter),
    money(creditLimit),
  ),
  ServerAcceptanceNote(:final text) => text,
};

/// "Acceptance needs for 2 cause(s) which are: …" — the web's red note, as a card: why the order
/// waits for a manager.
class AcceptanceBanner extends StatelessWidget {
  final List<AcceptanceCause> causes;

  /// The order's currency, for the prices in the causes.
  final String currency;

  const AcceptanceBanner({super.key, required this.causes, this.currency = 'BDT'});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(UISpace.space4),
      decoration: BoxDecoration(
        color: AppColors.danger50,
        borderRadius: UIRadius.lg,
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.gpp_maybe_outlined, size: UISpace.iconS, color: AppColors.danger700),
              const SizedBox(width: UISpace.space2),
              Expanded(child: LabelBold(l.salesAcceptanceTitle(causes.length), color: AppColors.danger700)),
            ],
          ),
          const SizedBox(height: UISpace.space2),
          for (final cause in causes)
            Padding(
              padding: const EdgeInsets.only(top: UISpace.space1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 7, right: UISpace.space2),
                    child: SizedBox(
                      width: 5,
                      height: 5,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: AppColors.danger700, shape: BoxShape.circle),
                      ),
                    ),
                  ),
                  Expanded(child: BodySmall(causeText(l, cause, currency: currency), color: AppColors.danger700)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The web's status bar — Draft › Sales Approval › (Zonal Approval ›) Approved — with the reached steps filled and
/// the current one in brand blue. A cancelled order shows Cancelled in red as its last step.
class SalesStatusStepper extends StatelessWidget {
  final SalesOrderStatus status;

  const SalesStatusStepper({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final steps = [
      SalesOrderStatus.draft,
      SalesOrderStatus.salesApproval,
      // Zonal Approval shows only for an order that is waiting on it.
      if (status == SalesOrderStatus.zonalApproval) SalesOrderStatus.zonalApproval,
      status == SalesOrderStatus.cancelled ? SalesOrderStatus.cancelled : SalesOrderStatus.approved,
    ];
    final current = status == SalesOrderStatus.cancelled ? steps.length - 1 : steps.indexOf(status);

    return Row(
      children: [
        for (final (i, step) in steps.indexed) ...[
          if (i > 0)
            Icon(
              Icons.chevron_right_rounded,
              size: UISpace.iconS,
              color: i <= current ? AppColors.primary : AppColors.fgFaint,
            ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: UISpace.space2, horizontal: UISpace.space1),
              decoration: BoxDecoration(
                color: switch (i) {
                  _ when i == current && step == SalesOrderStatus.cancelled => AppColors.danger50,
                  _ when i == current => AppColors.brand50,
                  _ => Colors.transparent,
                },
                borderRadius: UIRadius.md,
                border: Border.all(
                  color: i == current
                      ? (step == SalesOrderStatus.cancelled ? AppColors.danger.withValues(alpha: 0.25) : AppColors.brand100)
                      : AppColors.borderDefault,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: i == current
                    ? CaptionBold(
                        salesStatusLabel(l, step).$1,
                        color: step == SalesOrderStatus.cancelled ? AppColors.danger700 : AppColors.primary,
                      )
                    : Caption(
                        salesStatusLabel(l, step).$1,
                        color: i < current ? AppColors.fgSoft : AppColors.fgFaint,
                      ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// A customer's balance against their credit limit: two figures and, when over, a red note. With
/// [orderTotal], a third figure — the balance after this order — and a warning when the order
/// takes them over the limit (it will then need approval). [loading]: the server's figures are on
/// their way.
class CustomerCreditFigures extends StatelessWidget {
  final Customer customer;
  final double orderTotal;
  final bool loading;

  const CustomerCreditFigures({super.key, required this.customer, this.orderTotal = 0, this.loading = false});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final after = customer.balance + orderTotal;
    final crossing = !customer.overCreditLimit && customer.creditLimit > 0 && orderTotal > 0 && after > customer.creditLimit;

    // Each amount short (K, M, B); a tap shows it in full in the common amount bubble.
    Widget figure(String label, double amount, {Color? ink}) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space2Half),
        decoration: const BoxDecoration(color: AppColors.bgMuted, borderRadius: UIRadius.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The label keeps its size and takes two lines when it needs them ("After this
            // order"); the boxes still match, as they stretch to the tallest. The amount stays
            // on the bottom line of every box.
            Overline(label, color: AppColors.fgMuted),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: DashboardAmountTooltip(
                  value: amount,
                  format: money,
                  label: label,
                  enabled: moneyShort(amount) != money(amount),
                  child: LabelBold(moneyShort(amount), color: ink),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The boxes stretch to the tallest one.
        IntrinsicHeight(
          child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            figure(l.salesBalance, customer.balance, ink: customer.overCreditLimit ? AppColors.danger700 : null),
            const SizedBox(width: UISpace.space2),
            figure(l.salesCreditLimit, customer.creditLimit),
            if (orderTotal > 0) ...[
              const SizedBox(width: UISpace.space2),
              figure(l.salesAfterOrder, after, ink: crossing || customer.overCreditLimit ? AppColors.danger700 : null),
            ],
          ],
          ),
        ),
        if (loading) ...[
          const SizedBox(height: UISpace.space1),
          Caption(l.salesCheckingCredit, color: AppColors.fgMuted),
        ],
        if (crossing) ...[
          const SizedBox(height: UISpace.space2),
          DetailFooterNote(
            icon: AssetIcons.triangleAlert,
            text: l.salesWillCrossLimit(money(after - customer.creditLimit)),
            iconColor: AppColors.danger,
          ),
        ],
        if (customer.overCreditLimit) ...[
          const SizedBox(height: UISpace.space2),
          DetailFooterNote(icon: AssetIcons.triangleAlert, text: l.salesOverLimit, iconColor: AppColors.danger),
        ],
      ],
    );
  }
}
