import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';

/// Sales orders: the customers and products to sell, the form's choices, and the orders.
abstract class SalesOrderRepository {
  /// Matched against the customer's name and code.
  /// As the web form: customers (not contacts, not deprecated) of [region] when given.
  /// [limit] at a time from [offset], by name.
  Future<Either<Failure, List<Customer>>> getCustomers({
    String search = '',
    RegionType? region,
    int offset = 0,
    int limit = 20,
  });

  /// Sales channels, order types, pricelists, delivery modes, operating units, payment terms.
  Future<Either<Failure, SalesOrderOptions>> getOptions();

  /// Matched against the product's name and code.
  /// Saleable products, [limit] at a time from [offset], searched by name or code.
  Future<Either<Failure, List<Product>>> getProducts({String search = '', int offset = 0, int limit = 20});

  /// Saves the order: as a draft, or sent for sales approval ([submit]). Offline it is kept on the
  /// phone and goes out by itself.
  Future<Either<Failure, SalesOrder>> save({
    required OrderHeader header,
    required List<OrderLineDraft> lines,
    required bool submit,
    List<OrderAttachment> attachments = const [],
  });

  /// Saves changes to draft order [id] (its header and lines), and submits it when [submit].
  Future<Either<Failure, SalesOrder>> update({
    required int id,
    required OrderHeader header,
    required List<OrderLineDraft> lines,
    required bool submit,
    List<OrderAttachment> attachments = const [],
  });

  /// [customer] with the balance and credit limit the server works out for a new order now.
  Future<Either<Failure, Customer>> refreshCredit(Customer customer);

  /// [customer]'s unpaid invoices (oldest due first) and last payment. Offline, what was last seen.
  Future<Either<Failure, CustomerDues>> getDues(Customer customer);

  /// The unit price Odoo itself works out for [productId] on a new order for [customer] with
  /// [pricelistId] and [qty] — its pricelist rules in full (formulas, minimum quantities, dates,
  /// categories). Null when it can't be asked (offline, or the server gives none); the form then
  /// keeps the phone's pricelist price.
  Future<double?> priceOf({required Customer customer, int? pricelistId, required int productId, required double qty});

  /// For offline work: brings the customers onto the phone (the user's own, else everyone's, up to
  /// a limit). Answers how many.
  Future<Either<Failure, int>> downloadCustomers();

  /// For offline work: brings the saleable products onto the phone. Answers how many.
  Future<Either<Failure, int>> downloadProducts();

  /// One page of the signed-in salesperson's orders, newest first, filtered on the server.
  Future<Either<Failure, SalesOrderPage>> getOrders({
    SalesOrderQuery query = const SalesOrderQuery(),
    int offset = 0,
    int limit = SalesOrderPage.size,
  });

  /// Every order of the signed-in salesperson dated [from] on (no limit), for the dashboard.
  Future<Either<Failure, List<SalesOrder>>> getSalesSince(DateTime from);

  Future<Either<Failure, SalesOrderDetail>> getOrder(int id);

  /// A draft goes for sales approval.
  Future<Either<Failure, SalesOrderDetail>> submitDraft(int id);

  /// Only a draft, or one waiting for approval, can be cancelled.
  /// The order as a PDF, saved on the phone; answers the file's path. Offline, the copy saved by
  /// an earlier download.
  Future<Either<Failure, String>> downloadOrderPdf(int id, String number);

  Future<Either<Failure, SalesOrderDetail>> cancelOrder(int id, {String reason = ''});

  /// The user's customers (everyone's for a user with none), each with their last order and how
  /// many orders they made.
  Future<Either<Failure, List<CustomerActivity>>> getMyCustomers();

  /// A customer's latest orders, newest first.
  Future<Either<Failure, List<SalesOrder>>> getCustomerOrders(int customerId, {int limit = 10});

  /// Orders waiting for the signed-in user's approval, oldest first.
  Future<Either<Failure, List<SalesOrder>>> getApprovals();

  /// A zonal / divisional manager's salespeople: everyone who sold in their area, with how many
  /// orders and their last one (not cancelled).
  Future<Either<Failure, List<TeamMember>>> getTeam();

  /// Where the signed-in user approves, as "sales channel · state" (empty: at no level).
  Future<Either<Failure, List<String>>> myApprovalLevels();

  /// Whether the signed-in user is one of the order's approvers.
  Future<Either<Failure, bool>> isApproverOf(int id);

  Future<Either<Failure, SalesOrderDetail>> approveOrder(int id);

  Future<Either<Failure, SalesOrderDetail>> rejectOrder(int id, {String reason = ''});

  /// What the web form would fill in after [changed] fields (Odoo's `onchange` on the whole
  /// order): pricelist, payment terms, addresses, operating unit, the lines' prices, the sales
  /// programs that apply. Null when Odoo can't be asked (offline) or doesn't answer.
  Future<OrderSuggestion?> suggest({
    required OrderHeader header,
    required List<OrderLineDraft> lines,
    required List<String> changed,
  });

  /// The approved prices for an order of [customer] in functional unit [unitId] and customer type
  /// [customerType] ('retail' / 'corporate'), in [currency], by product id: the customer's own
  /// price before the general one, the payment term's before none, the latest approved first.
  Future<Either<Failure, Map<int, ApprovedPrice>>> approvedPrices({
    required Customer customer,
    required int unitId,
    required String customerType,
    int? paymentTermId,
    String? currency,
  });

  /// Odoo's onchange for one line after [changed]: commission, discounts and final discount as the
  /// web works them out, and the warning it would show. Null offline or without an answer.
  Future<LineChange?> lineChange({required OrderHeader header, required OrderLineDraft line, required LineField changed});

  /// The web's Discount button on order [id]: a % on every line, a % on the order, or an amount.
  Future<Either<Failure, SalesOrderDetail>> applyOrderDiscount(int id, OrderDiscountKind kind, double value);

  /// The web's Final Disc. wizard on one line of order [orderId].
  Future<Either<Failure, SalesOrderDetail>> setFinalDiscount({required int orderId, required int lineId, required double amount});

  /// The customer's confirmed proforma invoices (PI), for an L/C, TT or contract order.
  Future<Either<Failure, List<OrderOption>>> proformaInvoices(Customer customer);

  /// Order [id]'s log as the web's chatter shows it, newest first.
  Future<Either<Failure, List<OrderMessage>>> orderLog(int id);

  /// The files on order [id] in Odoo (documents and pictures uploaded with it).
  Future<Either<Failure, List<OrderDocument>>> orderDocuments(int id);

  /// Downloads [document] to the phone (once) and gives its path, to show or open.
  Future<Either<Failure, String>> documentFile(OrderDocument document);

  /// The sales programs (trade offers) running for [customer] today; or exactly [ids].
  Future<Either<Failure, List<SalesProgram>>> programsFor({required Customer customer, List<int> ids = const []});
}

/// What the orders list asks for: a status, a date range (whole days) and a search.
class SalesOrderQuery {
  /// Null: every status.
  final SalesOrderStatus? status;
  final DateTime? from;
  final DateTime? to;

  /// Matched against the order number and the customer (name or code).
  final String search;

  /// Only this salesperson's orders (a manager looking at one of their team); null: all in scope.
  final int? salespersonId;

  const SalesOrderQuery({this.status, this.from, this.to, this.search = '', this.salespersonId});
}

/// One page of orders, and how many match in all.
class SalesOrderPage {
  static const int size = 30;

  final List<SalesOrder> orders;
  final int total;

  const SalesOrderPage({required this.orders, required this.total});

}
