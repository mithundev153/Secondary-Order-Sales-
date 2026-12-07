import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/features/secondary_order/domain/entities/secondary_order_entities.dart';

/// What the secondary order screens need. Today `SecondaryOrderRepositoryMock` answers with sample
/// data; the API version implements the same methods, and nothing above this changes.
abstract class SecondaryOrderRepository {
  /// My outlets (route), matching [search] by name, code, owner or market.
  Future<Either<Failure, List<Outlet>>> getOutlets({String search = ''});

  Future<Either<Failure, List<SoCategory>>> getCategories();

  /// Every product, or those of [categoryId] / matching [search].
  Future<Either<Failure, List<SoProduct>>> getProducts({int? categoryId, String search = ''});

  /// The invoice-wide offers in force today.
  Future<Either<Failure, List<InvoiceOffer>>> getInvoiceOffers();

  Future<Either<Failure, SecondaryOrder>> submit({
    required Outlet outlet,
    required List<SoLine> lines,
    required PaymentType payment,
    required DateTime deliveryDate,
    String note = '',
  });

  /// My secondary orders, newest first.
  Future<Either<Failure, List<SecondaryOrder>>> getOrders();

  Future<Either<Failure, SecondaryOrderDetail>> getOrder(int id);

  /// Cancels an order the distributor has not confirmed yet.
  Future<Either<Failure, SecondaryOrderDetail>> cancelOrder(int id, {String reason = ''});
}
