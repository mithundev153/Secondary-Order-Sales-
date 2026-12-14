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

/// A customer's balance against their credit limit: two figures and, when over, a red note.
class CustomerCreditFigures extends StatelessWidget {
  final Customer customer;

  const CustomerCreditFigures({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    Widget figure(String label, String value, {Color? ink}) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: UISpace.space3, vertical: UISpace.space2Half),
        decoration: const BoxDecoration(color: AppColors.bgMuted, borderRadius: UIRadius.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Overline(label, color: AppColors.fgMuted),
            SizedBox(
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: LabelBold(value, color: ink),
              ),
            ),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            figure(l.salesBalance, money(customer.balance), ink: customer.overCreditLimit ? AppColors.danger700 : null),
            const SizedBox(width: UISpace.space2),
            figure(l.salesCreditLimit, money(customer.creditLimit)),
          ],
        ),
        if (customer.overCreditLimit) ...[
          const SizedBox(height: UISpace.space2),
          DetailFooterNote(icon: AssetIcons.triangleAlert, text: l.salesOverLimit, iconColor: AppColors.danger),
        ],
      ],
    );
  }
}
