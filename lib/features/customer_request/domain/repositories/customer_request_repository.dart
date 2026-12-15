import 'package:dartz/dartz.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/features/customer_request/domain/entities/customer_request.dart';

/// New-customer requests from the app, approved by an admin in Odoo.
abstract class CustomerRequestRepository {
  /// The functional units and customer types the form offers.
  Future<Either<Failure, CustomerRequestOptions>> getOptions();

  /// Customers already in Odoo (archived ones too) with the same mobile / phone or name. Empty
  /// offline.
  Future<Either<Failure, List<SimilarCustomer>>> findSimilar({required String name, required String mobile});

  /// Sends the request; offline it is kept on the phone and sent by the sync engine.
  Future<Either<Failure, CustomerRequestSent>> send(CustomerRequest request);

  /// The signed-in user's requests, newest first: those still on the phone, then Odoo's.
  Future<Either<Failure, List<RequestedCustomer>>> myRequests();
}
