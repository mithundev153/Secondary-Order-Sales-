import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/sales_order/domain/entities/sales_order_entities.dart';

/// Sales orders: the customers and products to sell, the form's choices, and the orders.
abstract class SalesOrderRepository {
  /// Matched against the customer's name and code.
  Future<Either<Failure, List<Customer>>> getCustomers({String search = ''});

  /// Sales channels, order types, pricelists, delivery modes, operating units, payment terms.
  Future<Either<Failure, SalesOrderOptions>> getOptions();

  /// Matched against the product's name and code.
  Future<Either<Failure, List<Product>>> getProducts({String search = ''});

  /// Saves the order: as a draft, or sent for sales approval ([submit]). Offline it is kept on the
  /// phone and goes out by itself.
  Future<Either<Failure, SalesOrder>> save({
    required OrderHeader header,
    required List<OrderLineDraft> lines,
    required bool submit,
    List<OrderAttachment> attachments = const [],
  });

  /// [customer] with the balance and credit limit the server works out for a new order now.
  Future<Either<Failure, Customer>> refreshCredit(Customer customer);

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
}

/// What the orders list asks for: a status, a date range (whole days) and a search.
class SalesOrderQuery {
  /// Null: every status.
  final SalesOrderStatus? status;
  final DateTime? from;
  final DateTime? to;

  /// Matched against the order number and the customer (name or code).
  final String search;

  const SalesOrderQuery({this.status, this.from, this.to, this.search = ''});
}

/// One page of orders, and how many match in all.
class SalesOrderPage {
  static const int size = 30;

  final List<SalesOrder> orders;
  final int total;

  const SalesOrderPage({required this.orders, required this.total});
}
