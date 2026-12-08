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
  });

  Future<Either<Failure, List<SalesOrder>>> getOrders();

  Future<Either<Failure, SalesOrderDetail>> getOrder(int id);

  /// A draft goes for sales approval.
  Future<Either<Failure, SalesOrderDetail>> submitDraft(int id);

  /// Only a draft, or one waiting for approval, can be cancelled.
  Future<Either<Failure, SalesOrderDetail>> cancelOrder(int id, {String reason = ''});
}
